import simd

/// Position of the other iPhone found by Nearby Interaction, which expects it to stand still
struct PositionHint {
    let ownWorld: SIMD3<Double>
    let peerWorld: SIMD3<Double>
    let deviation: Double
}
