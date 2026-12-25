import simd

/// Where the world of the other iPhone is, compared to the world of this one
///
/// Both worlds are aligned with gravity, so they only differ by a turn around the vertical axis and an offset
struct RelativePose {
    /// Turn from the world of the other iPhone to this one
    var yaw: Double
    
    /// A point in the world of the other iPhone
    var reference: SIMD3<Double>
    
    /// The same point in the world of this iPhone
    var position: SIMD3<Double>
    
    func ownWorldPosition(of peer: SIMD3<Double>) -> SIMD3<Double> {
        position + Self.turn(peer - reference, by: yaw)
    }
    
    /// Describes the same relation with another reference
    func moved(to newReference: SIMD3<Double>) -> RelativePose {
        RelativePose(yaw: yaw, reference: newReference, position: ownWorldPosition(of: newReference))
    }
    
    static func turn(_ vector: SIMD3<Double>, by yaw: Double) -> SIMD3<Double> {
        let c = cos(yaw)
        let s = sin(yaw)
        
        return [vector.x * c + vector.z * s, vector.y, vector.z * c - vector.x * s]
    }
    
    /// Shortest difference between two angles
    static func wrapped(_ angle: Double) -> Double {
        atan2(sin(angle), cos(angle))
    }
}
