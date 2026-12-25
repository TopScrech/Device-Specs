import simd

/// Direction of the other iPhone in the scene
struct PeerDirection {
    /// Unit vector (x right, y up, z towards the user), relative to where this iPhone is heading
    let vector: SIMD3<Double>
    
    /// False while it is only an approximate or an outdated direction
    let isReliable: Bool
}
