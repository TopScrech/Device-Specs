import simd

/// Finds the direction of the other iPhone from the movement of both
///
/// Anchors seen by both cameras tell where the iPhones are, UWB distances fill in until there are some
class PeerLocator {
    private var estimator = RelativePositionEstimator()
    private var lastMeasurementTime = -Double.infinity
    
    // This iPhone
    private var pose: TrackedPose?
    private var poseTime = -Double.infinity
    private var compassHeading: Double?
    private var northOffset: Double?
    private var recentPositions: [(time: Double, position: SIMD3<Double>)] = []
    
    // The other iPhone
    private var peerMotion: PeerMotion?
    private var peerMotionTime = -Double.infinity
    
    /// When the other iPhone was at its last position, according to the clock of this one
    private var peerPositionTime = 0.0
    private var clockOffset: Double?
    private var peerMessageTime = -Double.infinity
    
    /// Last direction compared to magnetic north, so that it survives short losses of tracking
    private var lastDirection: SIMD3<Double>?
    private var lastDirectionTime = -Double.infinity
    private var smoothYawCorrection = 0.0
    
    private var now = 0.0
    
    /// Whether the movement of this iPhone is followed, frames stop when the camera is interrupted
    var isTracking: Bool {
        pose?.isReliable == true && now - poseTime < 0.5
    }
    
    /// Whether the other iPhone shares its movement
    var isPeerTracking: Bool {
        now - peerMotionTime < 0.5
    }
    
    /// Whether nothing has arrived from the other iPhone for a while
    var isPeerSilent: Bool {
        now - peerMessageTime > 2
    }
    
    /// Movement to share with the other iPhone
    var motion: PeerMotion? {
        guard isTracking, let pose else {
            return nil
        }
        
        return PeerMotion(
            world: pose.world,
            position: Self.position(of: pose),
            northOffset: northOffset,
            shared: pose.sharedPositions,
            clockOffset: clockOffset
        )
    }
    
    /// Error of the compasses in the orientation of the other iPhone
    var peerYawCorrection: Double {
        smoothYawCorrection
    }
    
    // MARK: - Updates
    
    func update(pose newPose: TrackedPose, time: Double) {
        now = max(now, time)
        
        if let pose, pose.world != newPose.world {
            estimator.reset()
            northOffset = nil
            recentPositions = []
        }
        
        pose = newPose
        poseTime = time
        
        recentPositions.append((time, Self.position(of: newPose)))
        recentPositions.removeAll { time - $0.time > 1 }
    }
    
    /// - Parameter heading: Heading of this iPhone compared to magnetic north
    func update(compassHeading heading: Double, time: Double) {
        now = max(now, time)
        compassHeading = heading
        
        if isTracking, let pose, let trackedHeading = DeviceHeading.angle(cameraTransform: pose.transform) {
            let offset = trackedHeading - heading
            
            // Averages out short disturbances of the compass
            northOffset = northOffset.map {
                RelativePose.wrapped($0 + RelativePose.wrapped(offset - $0) * 0.03)
            } ?? RelativePose.wrapped(offset)
        }
        
        let correction = if let compassYaw, let yaw = anchorPose?.yaw ?? (estimator.isYawKnown ? estimator.pose?.yaw : nil) {
            RelativePose.wrapped(yaw - compassYaw)
        } else {
            0.0
        }
        
        smoothYawCorrection = RelativePose.wrapped(
            smoothYawCorrection + RelativePose.wrapped(correction - smoothYawCorrection) * 0.1
        )
    }
    
    /// - Parameter sentTime: Clock of the other iPhone when it sent the movement
    func update(peerMotion motion: PeerMotion?, sentTime: Double? = nil, time: Double) {
        now = max(now, time)
        peerMessageTime = time
        
        guard let motion, motion.position != nil else {
            return
        }
        
        if let peerMotion, peerMotion.world != motion.world {
            estimator.reset()
        }
        
        peerMotion = motion
        peerMotionTime = time
        peerPositionTime = time
        
        if let sentTime {
            // The fastest message tells the difference between the clocks, slowly adapts when they drift
            let offset = min(time - sentTime, clockOffset.map { $0 + 0.0005 } ?? .infinity)
            clockOffset = offset
            
            // Both offsets contain the delay of the messages, it cancels out between them
            let clockDifference = motion.clockOffset.map { (offset - $0) / 2 } ?? offset
            peerPositionTime = sentTime + clockDifference
        }
    }
    
    /// - Parameter distance: Distance measured by UWB
    func update(distance: Double, time: Double) {
        now = max(now, time)
        
        guard isTracking, isPeerTracking, let own = ownPosition, let peer = peerMotion?.position else {
            return
        }
        
        lastMeasurementTime = time
        
        estimator.add(
            distance: distance,
            own: own,
            peer: peer,
            compassYaw: compassYaw,
            time: time
        )
    }
    
    /// Forgets the other iPhone
    func resetPeer() {
        estimator.reset()
        peerMotion = nil
        peerMotionTime = -.infinity
        peerMessageTime = -.infinity
        clockOffset = nil
        lastDirection = nil
        smoothYawCorrection = 0
    }
    
    // MARK: - Direction
    
    /// Direction of the other iPhone, relative to where this one is heading
    func direction() -> PeerDirection? {
        guard
            isTracking, let pose,
            let heading = DeviceHeading.angle(cameraTransform: pose.transform),
            let offset,
            simd_length(offset.vector) > 0.01
        else {
            return nil
        }
        
        let vector = simd_normalize(RelativePose.turn(offset.vector, by: heading))
        
        if let compassHeading {
            lastDirection = RelativePose.turn(vector, by: -compassHeading)
            lastDirectionTime = now
        }
        
        return PeerDirection(vector: vector, isReliable: offset.isReliable)
    }
    
    /// Last known direction, only useful until one of the iPhones moves too far
    var rememberedDirection: PeerDirection? {
        guard let lastDirection, let compassHeading, now - lastDirectionTime < 5 else {
            return nil
        }
        
        return PeerDirection(vector: RelativePose.turn(lastDirection, by: compassHeading), isReliable: false)
    }
    
    private var offset: (vector: SIMD3<Double>, isReliable: Bool)? {
        guard isPeerTracking, let own = ownPosition, let peer = peerMotion?.position else {
            return nil
        }
        
        if let anchorPose {
            return (anchorPose.position - own, true)
        }
        
        // Follows both iPhones, but needs measured distances from time to time
        let isKnown = estimator.isDirectionKnown && now - lastMeasurementTime < 10
        return estimator.offset(own: own, peer: peer).map { ($0, isKnown) }
    }
    
    /// Position of the other iPhone in the world of this one, found through an anchor that both cameras know
    private var anchorPose: RelativePose? {
        guard isTracking, isPeerTracking, let pose, let peerMotion, let peer = peerMotion.position else {
            return nil
        }
        
        for shared in peerMotion.shared ?? [] {
            guard let anchor = pose.peerAnchors[shared.anchor] else {
                continue
            }
            
            let columns = anchor.columns
            let origin = SIMD3(Double(columns.3.x), Double(columns.3.y), Double(columns.3.z))
            
            // Anchors are placed without a turn, so their turn is the one between both worlds
            let yaw = atan2(-Double(columns.0.z), Double(columns.0.x))
            
            return RelativePose(yaw: yaw, reference: peer, position: origin + RelativePose.turn(shared.position, by: yaw))
        }
        
        return nil
    }
    
    /// Where this iPhone was when the other one sent its position
    ///
    /// Messages take a moment, so walking together would otherwise look like moving apart
    private var ownPosition: SIMD3<Double>? {
        guard let next = recentPositions.firstIndex(where: { $0.time >= peerPositionTime }) else {
            return recentPositions.last?.position
        }
        
        guard next > 0 else {
            return recentPositions[next].position
        }
        
        let (start, end) = (recentPositions[next - 1], recentPositions[next])
        let progress = (peerPositionTime - start.time) / max(end.time - start.time, 0.001)
        
        return simd_mix(start.position, end.position, SIMD3(repeating: progress))
    }
    
    /// Turn from the world of the other iPhone to this one according to the compasses
    private var compassYaw: Double? {
        guard let northOffset, let peerNorthOffset = peerMotion?.northOffset else {
            return nil
        }
        
        return RelativePose.wrapped(peerNorthOffset - northOffset)
    }
    
    private static func position(of pose: TrackedPose) -> SIMD3<Double> {
        let column = pose.transform.columns.3
        return SIMD3(Double(column.x), Double(column.y), Double(column.z))
    }
}
