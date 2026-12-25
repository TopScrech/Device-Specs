import ARKit

/// Tracks where this iPhone is and which way it points, in the same world that Nearby Interaction uses
class DevicePoseTracker: NSObject, ARSessionDelegate {
    let session = ARSession()
    
    var poseHandler: (@MainActor (TrackedPose) -> Void)?
    
    private var isRunning = false
    private var world = Int.random(in: 0..<1_000_000_000)
    private var lastReliableTime: TimeInterval?
    
    func start() {
        guard !isRunning else {
            return
        }
        
        isRunning = true
        session.delegate = self
        run()
    }
    
    private func run() {
        // Nearby Interaction only accepts gravity-aligned world tracking
        let config = ARWorldTrackingConfiguration()
        config.worldAlignment = .gravity
        session.run(config)
    }
    
    func stop() {
        isRunning = false
        session.delegate = nil
        session.pause()
        poseHandler = nil
    }
    
    private func handleFrame(_ transform: simd_float4x4, isReliable: Bool, time: TimeInterval) {
        if isReliable {
            // The movement in between is unknown after a longer loss, so earlier positions cannot be used
            if let lastReliableTime, time - lastReliableTime > 1 {
                startNewWorld()
            }
            
            lastReliableTime = time
        }
        
        poseHandler?(TrackedPose(transform: transform, isReliable: isReliable, world: world))
    }
    
    private func startNewWorld() {
        world += 1
        lastReliableTime = nil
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
        
        let isReliable = if case .normal = frame.camera.trackingState {
            true
        } else {
            false
        }
        
        Task { @MainActor [weak self] in
            self?.handleFrame(transform, isReliable: isReliable, time: time)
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
    
    // Nearby Interaction does not support relocalization
    nonisolated func sessionShouldAttemptRelocalization(_ session: ARSession) -> Bool {
        false
    }
}
