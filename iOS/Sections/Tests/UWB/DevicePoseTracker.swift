import ARKit

/// Tracks where this iPhone is and which way it points
///
/// Shares what the camera sees with the other iPhone, so that ARKit can find both in the same room
class DevicePoseTracker: NSObject, ARSessionDelegate {
    private nonisolated static let anchorPrefix = "uwb-"
    
    private let session = ARSession()
    
    var poseHandler: (@MainActor (TrackedPose) -> Void)?
    
    /// Data for the other iPhone and whether it must not get lost
    var collaborationHandler: (@MainActor (Data, Bool) -> Void)?
    
    private var isRunning = false
    private var world = Int.random(in: 0..<1_000_000_000)
    private var lastReliableTime: TimeInterval?
    
    /// Anchors placed by this iPhone, the newest one is last
    private var anchors: [ARAnchor] = []
    
    func start() {
        guard !isRunning else {
            return
        }
        
        isRunning = true
        session.delegate = self
        run()
    }
    
    private func run() {
        let config = ARWorldTrackingConfiguration()
        config.worldAlignment = .gravity
        config.isCollaborationEnabled = true
        session.run(config)
    }
    
    func stop() {
        isRunning = false
        session.delegate = nil
        session.pause()
        poseHandler = nil
        collaborationHandler = nil
    }
    
    /// Adds what the camera of the other iPhone has seen
    func receive(_ data: ARSession.CollaborationData) {
        session.update(with: data)
    }
    
    private func handleFrame(
        _ transform: simd_float4x4,
        isReliable: Bool,
        isDark: Bool,
        roomAnchors: [String: simd_float4x4],
        time: TimeInterval
    ) {
        if isReliable {
            // The movement in between is unknown after a longer loss, so earlier positions cannot be used
            if let lastReliableTime, time - lastReliableTime > 1 {
                startNewWorld()
            }
            
            lastReliableTime = time
            placeAnchor(near: transform)
        }
        
        let ownNames = Set(anchors.compactMap(\.name))
        
        // ARKit corrects the anchors over time, so their current places are used
        let sharedPositions = anchors.reversed().compactMap { anchor -> SharedPosition? in
            guard let name = anchor.name, let anchorTransform = roomAnchors[name] else {
                return nil
            }
            
            let position = (anchorTransform.inverse * transform).columns.3
            return SharedPosition(anchor: name, position: [Double(position.x), Double(position.y), Double(position.z)])
        }
        
        poseHandler?(
            TrackedPose(
                transform: transform,
                isReliable: isReliable,
                world: world,
                isDark: isDark,
                sharedPositions: sharedPositions,
                peerAnchors: roomAnchors.filter { !ownNames.contains($0.key) }
            )
        )
    }
    
    /// Keeps an anchor close by, positions relative to a distant one are less accurate
    private func placeAnchor(near transform: simd_float4x4) {
        if let last = anchors.last, simd_distance(last.transform.columns.3, transform.columns.3) < 1 {
            return
        }
        
        var anchorTransform = matrix_identity_float4x4
        anchorTransform.columns.3 = transform.columns.3
        
        let anchor = ARAnchor(name: Self.anchorPrefix + UUID().uuidString, transform: anchorTransform)
        session.add(anchor: anchor)
        anchors.append(anchor)
        
        // The previous one stays until the other iPhone has received the new one
        if anchors.count > 2 {
            session.remove(anchor: anchors.removeFirst())
        }
    }
    
    private func startNewWorld() {
        world += 1
        lastReliableTime = nil
        anchors.forEach(session.remove)
        anchors = []
    }
    
    private func handleFailure(isCameraDenied: Bool) async {
        startNewWorld()
        
        guard !isCameraDenied else {
            return
        }
        
        try? await Task.sleep(for: .seconds(1))
        
        if isRunning {
            run()
        }
    }
    
    // MARK: - ARSessionDelegate
    nonisolated func session(_ session: ARSession, didUpdate frame: ARFrame) {
        let transform = frame.camera.transform
        let time = frame.timestamp
        let isDark = frame.lightEstimate.map { $0.ambientIntensity < 100 } ?? false
        
        let isReliable = if case .normal = frame.camera.trackingState {
            true
        } else {
            false
        }
        
        var roomAnchors: [String: simd_float4x4] = [:]
        
        for anchor in frame.anchors {
            if let name = anchor.name, name.hasPrefix(Self.anchorPrefix) {
                roomAnchors[name] = anchor.transform
            }
        }
        
        Task { @MainActor [weak self, roomAnchors] in
            self?.handleFrame(
                transform,
                isReliable: isReliable,
                isDark: isDark,
                roomAnchors: roomAnchors,
                time: time
            )
        }
    }
    
    nonisolated func session(_ session: ARSession, didOutputCollaborationData data: ARSession.CollaborationData) {
        guard let encoded = try? NSKeyedArchiver.archivedData(withRootObject: data, requiringSecureCoding: true) else {
            return
        }
        
        let isCritical = data.priority == .critical
        
        Task { @MainActor [weak self] in
            self?.collaborationHandler?(encoded, isCritical)
        }
    }
    
    nonisolated func sessionWasInterrupted(_ session: ARSession) {
        Task { @MainActor [weak self] in
            self?.startNewWorld()
        }
    }
    
    nonisolated func session(_ session: ARSession, didFailWithError error: Error) {
        let isCameraDenied = (error as? ARError)?.code == .cameraUnauthorized
        
        Task { @MainActor [weak self] in
            await self?.handleFailure(isCameraDenied: isCameraDenied)
        }
    }
}
