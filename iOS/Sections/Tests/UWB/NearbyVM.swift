#if canImport(NearbyInteraction)
import SwiftUI
import ARKit
@preconcurrency import NearbyInteraction
@preconcurrency import MultipeerConnectivity
import OSLog

@Observable
class NearbyVM: NSObject, NISessionDelegate {
    private struct NearbyObjectsBox: @unchecked Sendable {
        nonisolated(unsafe) let value: [NINearbyObject]
        
        nonisolated init(value: [NINearbyObject]) {
            self.value = value
        }
    }
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "NearbyVM")
    private(set) var connectedDeviceName = ""
    private(set) var status = ""
    
    private(set) var distance = ""
    private(set) var peerDistance: Double?
    private(set) var sceneRange = UWBSceneLayout.ranges[0]
    
    // Unit vector pointing to the peer, nil when the direction is unknown
    private(set) var peerDirection: SIMD3<Double>?
    private(set) var isDirectionReliable = false
    private let locator = PeerLocator()
    
    private(set) var attitude = SceneAttitude()
    private(set) var ownShape = DeviceShape.current
    private(set) var ownDevice = SceneDevice(.current)
    private(set) var peerShape = DeviceShape.unknown
    private(set) var peerDevice = SceneDevice(.unknown)
    private let attitudeTracker = AttitudeTracker()
    private var latestPeerAttitude: simd_quatd?
    private var smoothPeerAttitude: simd_quatd?
    private var shouldSendAttitude = false
    private var latestPeerMessageTime: Double?
    
    private let nearbyDistanceThreshold: Float = 0.3
    private let supportsPreciseDistanceMeasurement = NISession.deviceCapabilities.supportsPreciseDistanceMeasurement
    
    // Camera assistance of Nearby Interaction expects the other iPhone to stand still, so both are tracked separately
    private let canUseCamera = ARWorldTrackingConfiguration.isSupported
    private var needsMoreLight = false
    private var poseTracker: DevicePoseTracker?
    
    /// Arrived before the camera of this iPhone was started
    private var pendingCollaborationData: [ARSession.CollaborationData] = []
    
    // What each iPhone still needs to find the direction
    private(set) var ownState = DirectionState.cameraStarting
    private(set) var peerState = DirectionState.cameraStarting
    
    /// What to do once both cameras are ready
    var nextStep: LocalizedStringResource? {
        guard ownState == .cameraReady, peerState.isCameraReady else {
            return nil
        }
        
        return "Hold iPhone upright and move it slowly from side to side to find the direction"
    }
    
    private var currentState: DirectionState {
        if isDirectionReliable {
            return .directionFound
        }
        
        guard canUseCamera else {
            return .unsupported
        }
        
        if [.denied, .restricted].contains(AVCaptureDevice.authorizationStatus(for: .video)) {
            return .cameraDenied
        }
        
        if locator.isTracking {
            return .cameraReady
        }
        
        return needsMoreLight ? .needsLight : .cameraStarting
    }
    
    private func updateState() {
        let state = currentState
        
        if state != ownState {
            ownState = state
        }
        
        // The other iPhone went silent, so its last state is outdated
        if locator.isPeerSilent, peerState != .cameraStarting {
            peerState = .cameraStarting
        }
    }
    
    enum DistanceDirectionState {
        case closeUpInFOV, notCloseUpInFOV, outOfFOV, unknown
    }
    
    // MARK: - Alert
    var showAlert = false
    var alertTitle = ""
    var alertMessage = ""
    
    // MARK: - Class variables
    var session: NISession?
    var peerDiscoveryToken: NIDiscoveryToken?
    let impactGenerator = UIImpactFeedbackGenerator(style: .medium)
    var currentDistanceDirectionState: DistanceDirectionState = .unknown
    var mpc: MPCSession?
    var connectedPeer: MCPeerID?
    var sharedTokenWithPeer = false
    var peerDisplayName: String?
    var pendingPeerToken: (peer: MCPeerID, token: NIDiscoveryToken)?
    private var isStopping = false
    
    override init() {
        super.init()
        startup()
        requestCameraAccess()
        
        attitudeTracker.start { [weak self] in
            self?.handleAttitudeUpdate($0)
        }
        
        logger.info("UWB init")
    }
    
    private func handleAttitudeUpdate(_ ownAttitude: simd_quatd) {
        // Fills the gaps between the messages from the other iPhone
        if let latestPeerAttitude {
            smoothPeerAttitude = smoothPeerAttitude.map { simd_slerp($0, latestPeerAttitude, 0.4) } ?? latestPeerAttitude
        }
        
        attitude.update(
            own: ownAttitude,
            peer: smoothPeerAttitude,
            peerYawCorrection: locator.peerYawCorrection,
            quarterTurns: quarterTurns
        )
        
        if let heading = attitude.heading {
            locator.update(compassHeading: heading, time: uptime)
        }
        
        updateState()
        
        // Every other update is enough for the other iPhone
        shouldSendAttitude.toggle()
        
        guard shouldSendAttitude, connectedPeer != nil else {
            return
        }
        
        let message = AttitudeMessage(ownAttitude, shape: ownShape, motion: locator.motion, state: ownState, time: uptime)
        
        if let data = try? JSONEncoder().encode(message) {
            mpc?.sendLiveDataToAllPeers(data: data)
        }
    }
    
    /// Clockwise turns of this iPhone from its portrait orientation
    private var quarterTurns: Int {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first
        
        let turns = switch scene?.effectiveGeometry.interfaceOrientation {
        case .landscapeLeft: 1
        case .landscapeRight: -1
        case .portraitUpsideDown: 2
        default: 0
        }
        
        // The unfolded iPhone Duo is in landscape when its outer display is in portrait
        return ownShape.isUnfolded ? turns - 1 : turns
    }
    
    private var uptime: Double {
        ProcessInfo.processInfo.systemUptime
    }
    
    private func handlePeerMessage(_ message: AttitudeMessage) {
        guard let attitude = message.attitude else {
            return
        }
        
        if let time = message.time {
            guard time > latestPeerMessageTime ?? -.infinity else {
                return
            }
            
            latestPeerMessageTime = time
        }
        
        latestPeerAttitude = attitude
        updatePeerShape(message.shape)
        locator.update(peerMotion: message.motion, sentTime: message.time, time: uptime)
        
        let state = message.state ?? (message.motion == nil ? .cameraStarting : .cameraReady)
        
        if state != peerState {
            peerState = state
        }
    }
    
    private func forgetPeer() {
        latestPeerAttitude = nil
        smoothPeerAttitude = nil
        latestPeerMessageTime = nil
        peerState = .cameraStarting
        locator.resetPeer()
        
        // What both cameras have shared so far does not reach a new connection
        poseTracker?.stop()
        poseTracker = nil
        pendingCollaborationData = []
    }
    
    func updateFold(_ pose: IntroDevicePose) {
        var shape = ownShape
        shape.isUnfolded = pose.fold == .open
        shape.bend = pose.bend
        
        if !shape.hasSameModel(as: ownShape) {
            ownDevice = SceneDevice(shape)
        }
        
        ownShape = shape
    }
    
    private func updatePeerShape(_ shape: DeviceShape?) {
        guard let shape, shape != peerShape else {
            return
        }
        
        if !shape.hasSameModel(as: peerShape) {
            peerDevice = SceneDevice(shape)
        }
        
        peerShape = shape
    }
    
    private func requestCameraAccess() {
        guard canUseCamera, AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined else {
            return
        }
        
        Task { [weak self] in
            guard await AVCaptureDevice.requestAccess(for: .video) else {
                return
            }
            
            // Ranging may have already started without the camera
            if let self, peerDiscoveryToken != nil {
                startTracking()
            }
        }
    }
    
    private func runSession(with peerToken: NIDiscoveryToken) {
        session?.run(NINearbyPeerConfiguration(peerToken: peerToken))
        startTracking()
    }
    
    private func startTracking() {
        guard
            canUseCamera,
            poseTracker == nil,
            connectedPeer != nil,
            AVCaptureDevice.authorizationStatus(for: .video) == .authorized
        else {
            return
        }
        
        let tracker = DevicePoseTracker()
        
        tracker.poseHandler = { [weak self] in
            self?.handlePoseUpdate($0)
        }
        
        tracker.collaborationHandler = { [weak self] data, isCritical in
            if isCritical {
                self?.mpc?.sendDataToAllPeers(data: data)
            } else {
                self?.mpc?.sendLiveDataToAllPeers(data: data)
            }
        }
        
        poseTracker = tracker
        tracker.start()
        
        pendingCollaborationData.forEach(tracker.receive)
        pendingCollaborationData = []
    }
    
    private func receiveCollaborationData(_ data: ARSession.CollaborationData) {
        if let poseTracker {
            poseTracker.receive(data)
        } else if canUseCamera {
            pendingCollaborationData.append(data)
        }
    }
    
    private func handlePoseUpdate(_ pose: TrackedPose) {
        locator.update(pose: pose, time: uptime)
        needsMoreLight = pose.isDark
        
        // Follows this iPhone between UWB updates
        if peerDistance != nil, let direction = locator.direction() {
            updateDirection(direction)
        }
    }
    
    private func updateDirection(_ direction: PeerDirection?) {
        peerDirection = direction?.vector
        isDirectionReliable = direction?.isReliable ?? false
    }
    
    private func startup() {
        isStopping = false
        session = NISession()
        session?.delegate = self
        
        // Because the session is new, reset the token-shared flag
        sharedTokenWithPeer = false
        
        // If `connectedPeer` exists, share the discovery token, if needed
        guard connectedPeer != nil && mpc != nil else {
            updateInformationLabel("Discovering peer")
            startupMPC()
            
            // Set the display state
            currentDistanceDirectionState = .unknown
            return
        }
        
        guard let myToken = session?.discoveryToken else {
            logger.error("Unable to get local discovery token")
            updateInformationLabel("Unable to start UWB session")
            return
        }
        
        updateInformationLabel("Initializing")
        
        if !sharedTokenWithPeer {
            shareMyDiscoveryToken(myToken)
        }
        
        guard let peerToken = peerDiscoveryToken else {
            return
        }
        
        runSession(with: peerToken)
    }
    
    // MARK: - `NISessionDelegate`
    nonisolated func session(
        _ session: NISession,
        didUpdate nearbyObjects: [NINearbyObject]
    ) {
        let nearbyObjectsBox = NearbyObjectsBox(value: nearbyObjects)
        
        Task { @MainActor [weak self] in
            self?.handleSessionUpdate(nearbyObjectsBox.value)
        }
    }
    
    private func handleSessionUpdate(_ nearbyObjects: [NINearbyObject]) {
        guard let peerToken = peerDiscoveryToken else {
            return
        }
        
        // Find the right peer
        let peerObj = nearbyObjects.first { obj -> Bool in
            obj.discoveryToken == peerToken
        }
        
        guard let nearbyObjectUpdate = peerObj else {
            return
        }
        
        if let distance = nearbyObjectUpdate.distance {
            locator.update(distance: Double(max(distance, 0)), time: uptime)
        }
        
        // Update the the state and visualizations
        let nextState = getDistanceDirectionState(from: nearbyObjectUpdate)
        updateVisualization(from: currentDistanceDirectionState, to: nextState, with: nearbyObjectUpdate)
        currentDistanceDirectionState = nextState
        
        if nearbyObjectUpdate.distance != nil || peerDirection != nil {
            updateInformationLabel("Ranging active")
        } else {
            updateInformationLabel("Ranging, but values are unavailable")
        }
    }
    
    nonisolated func session(
        _ session: NISession,
        didRemove nearbyObjects: [NINearbyObject],
        reason: NINearbyObject.RemovalReason
    ) {
        let nearbyObjectsBox = NearbyObjectsBox(value: nearbyObjects)
        
        Task { @MainActor [weak self] in
            self?.handleSessionRemoval(nearbyObjectsBox.value, reason: reason)
        }
    }
    
    private func handleSessionRemoval(
        _ nearbyObjects: [NINearbyObject],
        reason: NINearbyObject.RemovalReason
    ) {
        guard let peerToken = peerDiscoveryToken else {
            return
        }
        
        // Find the right peer
        let peerObj = nearbyObjects.first { obj -> Bool in
            obj.discoveryToken == peerToken
        }
        
        if peerObj == nil {
            return
        }
        
        currentDistanceDirectionState = .unknown
        clearMeasurements()
        
        switch reason {
        case .peerEnded:
            peerDiscoveryToken = nil
            pendingPeerToken = nil
            
            session?.invalidate()
            
            startup()
            
            updateInformationLabel("Peer Ended")
            
        case .timeout:
            if let config = session?.configuration {
                session?.run(config)
            }
            
            updateInformationLabel("Peer Timeout")
            
        @unknown default:
            logger.error("Unhandled nearby object removal reason")
            updateInformationLabel("Peer unavailable")
        }
    }
    
    nonisolated func sessionWasSuspended(_ session: NISession) {
        Task { @MainActor [weak self] in
            self?.handleSessionSuspended()
        }
    }
    
    private func handleSessionSuspended() {
        currentDistanceDirectionState = .unknown
        updateInformationLabel("Session suspended")
    }
    
    nonisolated func sessionSuspensionEnded(_ session: NISession) {
        Task { @MainActor [weak self] in
            self?.handleSessionSuspensionEnded()
        }
    }
    
    private func handleSessionSuspensionEnded() {
        // Session suspension ended. The session can now be run again
        if let config = session?.configuration, supportsPreciseDistanceMeasurement {
            session?.run(config)
        } else {
            startup()
        }
        
        connectedDeviceName = peerDisplayName ?? ""
    }
    
    nonisolated func session(_ session: NISession, didInvalidateWith error: Error) {
        Task { @MainActor [weak self] in
            self?.handleSessionInvalidation(error)
        }
    }
    
    private func handleSessionInvalidation(_ error: Error) {
        currentDistanceDirectionState = .unknown
        
        if isStopping {
            return
        }
        
        if case NIError.userDidNotAllow = error {
            updateInformationLabel("Nearby Interactions access required in Settings")
            alertTitle = String(localized: "Access Required")
            alertMessage = String(localized: "Allow Device Specs to access nearby devices in Settings")
            showAlert = true
            return
        }
        
        // If the app lacks user approval for Nearby Interaction, present
        // an option to go to Settings where the user can update the access
        //        if case NIError.userDidNotAllow = error {
        //            if #available(iOS 15, *) {
        //                // In iOS 15.0, Settings persists Nearby Interaction access
        //                updateInformationLabel("Nearby Interactions access required. You can change access for NIPeekaboo in Settings.")
        //                // Create an alert that directs the user to Settings
        //                let accessAlert = UIAlertController(title: "Access Required",
        //                                                    message: """
        //                                                    NIPeekaboo requires access to Nearby Interactions for this sample app.
        //                                                    Use this string to explain to users which functionality will be enabled if they change
        //                                                    Nearby Interactions access in Settings.
        //                                                    """,
        //                                                    preferredStyle: .alert)
        //                accessAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        //                accessAlert.addAction(UIAlertAction(title: "Go to Settings", style: .default) {_ in
        //                    // Send the user to the app's Settings to update Nearby Interactions access
        //                    if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
        //                        UIApplication.shared.open(settingsURL, options: [:], completionHandler: nil)
        //                    }
        //                })
        //
        //                // Display the alert
        //                present(accessAlert, animated: true, completion: nil)
        //            } else {
        //                // Before iOS 15.0, ask the user to restart the app so the
        //                // framework can ask for Nearby Interaction access again
        //                updateInformationLabel("Nearby Interactions access required. Restart NIPeekaboo to allow access")
        //            }
        //
        //            return
        //        }
        
        startup()
    }
    
    // MARK: - Discovery token sharing and receiving using MPC
    private func startupMPC() {
        if mpc == nil {
            // Prevent Simulator from finding devices
#if targetEnvironment(simulator)
            let identity = "dev.topscrech.Device-Specs.simulator"
#else
            let identity = "dev.topscrech.Device-Specs"
#endif
            mpc = MPCSession(service: "specs", identity: identity, maxPeers: 1)
            mpc?.peerConnectedHandler = connectedToPeer
            mpc?.peerDataHandler = dataReceivedHandler
            mpc?.peerDisconnectedHandler = disconnectedFromPeer
            mpc?.failureHandler = mpcFailed
        }
        
        mpc?.start()
    }
    
    private func connectedToPeer(peer: MCPeerID) {
        guard let myToken = session?.discoveryToken else {
            logger.error("Missing discovery token while connecting to peer")
            updateInformationLabel("Unable to initialize UWB session")
            return
        }
        
        if connectedPeer != nil {
            logger.error("Ignoring duplicate peer connection for \(peer.displayName, privacy: .public)")
            return
        }
        
        connectedPeer = peer
        peerDisplayName = peer.displayName
        connectedDeviceName = peerDisplayName ?? ""
        updateInformationLabel("Connected to \(connectedDeviceName)")
        
        if !sharedTokenWithPeer {
            shareMyDiscoveryToken(myToken)
        }
        
        if let pendingPeerToken, pendingPeerToken.peer == peer {
            self.pendingPeerToken = nil
            peerDidShareDiscoveryToken(peer: peer, token: pendingPeerToken.token)
        }
    }
    
    private func disconnectedFromPeer(_ peer: MCPeerID) {
        if connectedPeer == peer {
            connectedPeer = nil
            sharedTokenWithPeer = false
            pendingPeerToken = nil
            peerDiscoveryToken = nil
            forgetPeer()
            clearMeasurements()
            updateInformationLabel("Peer disconnected")
        }
    }
    
    private func dataReceivedHandler(data: Data, peer: MCPeerID) {
        if let message = try? JSONDecoder().decode(AttitudeMessage.self, from: data) {
            if peer == connectedPeer {
                handlePeerMessage(message)
            }
            
            return
        }
        
        let object = try? NSKeyedUnarchiver.unarchivedObject(
            ofClasses: [NIDiscoveryToken.self, ARSession.CollaborationData.self],
            from: data
        )
        
        if let collaborationData = object as? ARSession.CollaborationData {
            if peer == connectedPeer {
                receiveCollaborationData(collaborationData)
            }
            
            return
        }
        
        guard let discoveryToken = object as? NIDiscoveryToken else {
            logger.error("Failed to decode data from peer")
            return
        }
        
        updateInformationLabel("Received peer token")
        peerDidShareDiscoveryToken(peer: peer, token: discoveryToken)
    }
    
    private func shareMyDiscoveryToken(_ token: NIDiscoveryToken) {
        guard
            let encodedData = try? NSKeyedArchiver.archivedData(withRootObject: token, requiringSecureCoding: true)
        else {
            logger.error("Failed to encode local discovery token")
            return
        }
        
        mpc?.sendDataToAllPeers(data: encodedData)
        sharedTokenWithPeer = true
        updateInformationLabel("Shared discovery token")
    }
    
    private func peerDidShareDiscoveryToken(peer: MCPeerID, token: NIDiscoveryToken) {
        guard connectedPeer != nil else {
            pendingPeerToken = (peer, token)
            updateInformationLabel("Waiting for peer handshake")
            return
        }
        
        guard connectedPeer == peer else {
            logger.error("Ignoring discovery token from unexpected peer: \(peer.displayName, privacy: .public)")
            updateInformationLabel("Ignoring unexpected peer token")
            return
        }
        
        // Create a configuration
        peerDiscoveryToken = token
        
        guard supportsPreciseDistanceMeasurement else {
            updateInformationLabel("UWB is unavailable on this device")
            return
        }
        
        runSession(with: token)
        updateInformationLabel("Starting UWB session")
    }
    
    private func mpcFailed(_ message: String) {
        logger.error("\(message, privacy: .public)")
        updateStatus(message)
    }
    
    // MARK: - Visualizations
    private func isNearby(_ distance: Float) -> Bool {
        distance < nearbyDistanceThreshold
    }
    
    private func getDistanceDirectionState(from nearbyObject: NINearbyObject) -> DistanceDirectionState {
        let directionAvailable = direction(to: nearbyObject) != nil
        
        if nearbyObject.distance == nil && !directionAvailable {
            return .unknown
        }
        
        let isNearby = nearbyObject.distance.map(isNearby(_:)) ?? false
        
        if isNearby && directionAvailable {
            return .closeUpInFOV
        }
        
        if !isNearby && directionAvailable {
            return .notCloseUpInFOV
        }
        
        return .outOfFOV
    }
    
    /// Prefers a position in the room, the antennas of many iPhones cannot measure a direction
    private func direction(to peer: NINearbyObject) -> PeerDirection? {
        if let direction = locator.direction() {
            return direction
        }
        
        // Measured by the antennas, relative to the sides of this iPhone
        if let direction = peer.direction {
            return PeerDirection(vector: attitude.own.act(SIMD3<Double>(direction)), isReliable: true)
        }
        
        return locator.rememberedDirection
    }
    
    private func updateMeasurements(with peer: NINearbyObject) {
        connectedDeviceName = peerDisplayName ?? ""
        updateDirection(direction(to: peer))
        
        if let newDistance = peer.distance {
            let clampedDistance = max(newDistance, 0)
            sceneRange = UWBSceneLayout.range(
                for: Double(clampedDistance),
                current: peerDistance == nil ? nil : sceneRange
            )
            peerDistance = Double(clampedDistance)
            distance = clampedDistance.formatted(.number.precision(.fractionLength(2))) + " m"
        }
    }
    
    private func clearMeasurements() {
        distance = ""
        peerDistance = nil
        updateDirection(nil)
    }
    
    private func updateVisualization(
        from currentState: DistanceDirectionState,
        to nextState: DistanceDirectionState,
        with peer: NINearbyObject
    ) {
        if currentState == .notCloseUpInFOV && nextState == .closeUpInFOV || currentState == .unknown {
            impactGenerator.impactOccurred()
        }
        
        withAnimation(.easeOut(duration: 0.3)) {
            updateMeasurements(with: peer)
        }
    }
    
    private func updateInformationLabel(_ description: LocalizedStringResource) {
        updateStatus(String(localized: description))
    }
    
    private func updateStatus(_ description: String) {
        withAnimation(.easeOut(duration: 0.3)) {
            status = description
        }
    }
    
    func stop() {
        guard !isStopping else {
            return
        }
        
        isStopping = true
        session?.delegate = nil
        session?.invalidate()
        session = nil
        
        poseTracker?.stop()
        poseTracker = nil
        attitudeTracker.stop()
        forgetPeer()
        
        mpc?.peerConnectedHandler = nil
        mpc?.peerDataHandler = nil
        mpc?.peerDisconnectedHandler = nil
        mpc?.failureHandler = nil
        mpc?.invalidate()
        mpc = nil
        
        peerDiscoveryToken = nil
        connectedPeer = nil
        peerDisplayName = nil
        pendingPeerToken = nil
        sharedTokenWithPeer = false
        currentDistanceDirectionState = .unknown
        connectedDeviceName = ""
        status = ""
        clearMeasurements()
    }
}

#endif
