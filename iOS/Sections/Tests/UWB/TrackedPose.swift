import simd

/// Pose of the camera in a single frame
struct TrackedPose {
    let transform: simd_float4x4
    
    /// Whether the camera sees enough to follow the movement
    let isReliable: Bool
    
    /// Changes when the tracked world starts over
    let world: Int
    
    var isDark = false
    
    /// Position relative to the anchors of this iPhone
    var sharedPositions: [SharedPosition] = []
    
    /// Anchors of the other iPhone in the world of this one, available once both cameras have seen the same place
    var peerAnchors: [String: simd_float4x4] = [:]
}
