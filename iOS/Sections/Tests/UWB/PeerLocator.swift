import simd

/// Combines the movement of both iPhones with UWB distances into a direction for the scene
class PeerLocator {
    private var estimator = RelativePositionEstimator()
    
    // This iPhone
    private var pose: TrackedPose?
    private var poseTime = -Double.infinity
    private var compassHeading: Double?
    private var northOffset: Double?
    
    // The other iPhone
    private var peerMotion: PeerMotion?
    private var peerMotionTime = -Double.infinity
    private var peerMessageTime = -Double.infinity
    
    // Found by Nearby Interaction in the world of this iPhone
    private var nearbyPosition: SIMD3<Double>?
    private var nearbyPositionTime = -Double.infinity
    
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
    
    /// Whether the other iPhone is connected, but cannot follow its movement
    var isPeerTrackingLost: Bool {
        now - peerMessageTime < 2 && now - peerMotionTime > 2
    }
    
    /// Movement to share with the other iPhone
    var motion: PeerMotion? {
        guard isTracking, let pose else {
            return nil
        }
        
        return PeerMotion(world: pose.world, position: Self.position(of: pose), northOffset: northOffset)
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
            nearbyPosition = nil
            northOffset = nil
        }
        
        pose = newPose
        poseTime = time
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
        
        let correction = if estimator.isYawKnown, let yaw = estimator.pose?.yaw, let compassYaw {
            RelativePose.wrapped(yaw - compassYaw)
        } else {
            0.0
        }
        
        smoothYawCorrection = RelativePose.wrapped(
            smoothYawCorrection + RelativePose.wrapped(correction - smoothYawCorrection) * 0.1
        )
    }
    
    func update(peerMotion motion: PeerMotion?, time: Double) {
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
    }
    
    func update(distance: Double, nearbyPosition newPosition: SIMD3<Double>?, time: Double) {
        now = max(now, time)
        
        if let newPosition {
            nearbyPosition = newPosition
            nearbyPositionTime = time
        } else if time - nearbyPositionTime > 3 {
            // The other iPhone may have moved since it was last located
            nearbyPosition = nil
        }
        
        guard isTracking, isPeerTracking, let pose, let peer = peerMotion?.position else {
            return
        }
        
        estimator.add(
            distance: distance,
            own: Self.position(of: pose),
            peer: peer,
            compassYaw: compassYaw,
            nearbyPosition: newPosition,
            time: time
        )
    }
    
    /// Forgets the tracked world of this iPhone
    func resetTracking() {
        estimator.reset()
        pose = nil
        poseTime = -.infinity
        northOffset = nil
        nearbyPosition = nil
    }
    
    /// Forgets the other iPhone
    func resetPeer() {
        estimator.reset()
        peerMotion = nil
        peerMotionTime = -.infinity
        peerMessageTime = -.infinity
        nearbyPosition = nil
        lastDirection = nil
        smoothYawCorrection = 0
    }
    
    // MARK: - Direction
    
    /// Direction of the other iPhone, relative to where this one is heading
    func direction() -> PeerDirection? {
        guard
            isTracking, let pose,
            let heading = DeviceHeading.angle(cameraTransform: pose.transform),
            let offset = offset(from: Self.position(of: pose)),
            simd_length(offset.vector) > 0.01
        else {
            return isTracking && isPeerTracking ? rememberedDirection : nil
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
    
    private func offset(from own: SIMD3<Double>) -> (vector: SIMD3<Double>, isReliable: Bool)? {
        if isPeerTracking, let peer = peerMotion?.position {
            return estimator.offset(own: own, peer: peer).map { ($0, estimator.isDirectionKnown) }
        }
        
        // Only right while the other iPhone stands still, which is unknown without its movement
        return nearbyPosition.map { ($0 - own, false) }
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
