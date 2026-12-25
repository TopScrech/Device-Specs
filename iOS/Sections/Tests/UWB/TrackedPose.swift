import simd

/// Pose of the camera in a single frame
struct TrackedPose {
    let transform: simd_float4x4
    
    /// Whether the camera sees enough to follow the movement
    let isReliable: Bool
    
    /// Changes when the tracked world starts over
    let world: Int
}
