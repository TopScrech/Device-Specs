import simd

/// Coordinates along the outer wall of the frame, used to place the controls and vents
struct VisionIntroRim {
    private let points: [SIMD2<Float>]
    private let distances: [Float]
    
    init(_ edge: [SIMD2<Float>]) {
        points = edge
        
        var total: Float = 0
        distances = edge.indices.map {
            if $0 > 0 {
                total += simd_distance(edge[$0], edge[$0 - 1])
            }
            
            return total
        }
    }
    
    /// Distance along the edge at which it crosses x
    func distance(atX x: Float) -> Float {
        let index = points.firstIndex { $0.x >= x } ?? points.count - 1
        return distances[index]
    }
    
    /// `z` runs along the depth of the wall, `height` away from it
    func point(at distance: Float, z: Float, height: Float, flipped: Bool = false) -> SIMD3<Float> {
        let index = min(max(distances.firstIndex { $0 >= distance } ?? points.count - 1, 1), points.count - 1)
        let start = points[index - 1]
        let end = points[index]
        let length = max(distances[index] - distances[index - 1], 1e-6)
        let base = start + (end - start) * ((distance - distances[index - 1]) / length)
        
        let tangent = simd_normalize(end - start)
        let normal = SIMD2(-tangent.y, tangent.x) * (flipped ? -1 : 1)
        let result = base + normal * height
        
        return SIMD3(result.x, result.y, z)
    }
}
