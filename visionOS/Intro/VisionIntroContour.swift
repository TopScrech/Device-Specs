import simd

/// Closed outline split into an upper and a lower edge, both running left to right with matching point counts,
/// so faces can be filled with strips between the two edges
struct VisionIntroContour {
    var upper: [SIMD2<Float>]
    var lower: [SIMD2<Float>]
    
    /// Clockwise from the leftmost point, over the top and back along the bottom
    var points: [SIMD2<Float>] {
        upper + lower.reversed()
    }
    
    init(upper: [SIMD2<Float>], lower: [SIMD2<Float>]) {
        self.upper = upper
        self.lower = lower
    }
    
    init(points: [SIMD2<Float>]) {
        let half = points.count / 2
        
        upper = Array(points[..<half])
        lower = points[half...].reversed()
    }
    
    func map(_ transform: (SIMD2<Float>) -> SIMD2<Float>) -> Self {
        Self(upper: upper.map(transform), lower: lower.map(transform))
    }
    
    /// Moves every point inwards along its normal
    func inset(by distance: Float) -> Self {
        let points = points
        
        let moved = points.indices.map { index -> SIMD2<Float> in
            var previous = index
            var next = index
            
            // Skips duplicated points, such as the shared ends of the two edges
            repeat {
                previous = (previous + points.count - 1) % points.count
            } while previous != index && simd_distance(points[previous], points[index]) < 1e-5
            
            repeat {
                next = (next + 1) % points.count
            } while next != index && simd_distance(points[next], points[index]) < 1e-5
            
            let tangent = simd_normalize(points[next] - points[previous])
            
            return points[index] + SIMD2(tangent.y, -tangent.x) * distance
        }
        
        return Self(points: moved)
    }
    
    /// Adds points between distant neighbours
    func subdivided(maxLength: Float) -> Self {
        func split(_ edge: [SIMD2<Float>]) -> [SIMD2<Float>] {
            zip(edge, edge.dropFirst()).flatMap { start, end in
                let count = max(Int((simd_distance(start, end) / maxLength).rounded(.up)), 1)
                
                return (0..<count).map {
                    start + (end - start) * (Float($0) / Float(count))
                }
            } + edge.suffix(1)
        }
        
        return Self(upper: split(upper), lower: split(lower))
    }
    
    static func ellipse(center: SIMD2<Float> = .zero, radius: SIMD2<Float>, segments: Int = 24) -> Self {
        func edge(_ sign: Float) -> [SIMD2<Float>] {
            (0...segments).map {
                let angle = Float.pi * Float($0) / Float(segments)
                return center + SIMD2(-cos(angle), sin(angle) * sign) * radius
            }
        }
        
        return Self(upper: edge(1), lower: edge(-1))
    }
    
    static func circle(center: SIMD2<Float> = .zero, radius: Float, segments: Int = 24) -> Self {
        ellipse(center: center, radius: SIMD2(repeating: radius), segments: segments)
    }
    
    static func roundedRect(
        center: SIMD2<Float> = .zero,
        size: SIMD2<Float>,
        cornerRadius: Float,
        rotation: Float = 0
    ) -> Self {
        let half = size / 2
        let radius = min(cornerRadius, half.x, half.y)
        let steps = 8
        
        func edge(_ sign: Float) -> [SIMD2<Float>] {
            let left = (0...steps).map { step -> SIMD2<Float> in
                let angle = Float.pi / 2 * Float(step) / Float(steps)
                return SIMD2(-half.x + radius - cos(angle) * radius, (half.y - radius + sin(angle) * radius) * sign)
            }
            
            return left + left.reversed().map { SIMD2(-$0.x, $0.y) }
        }
        
        let turn = simd_float2x2(columns: (SIMD2(cos(rotation), sin(rotation)), SIMD2(-sin(rotation), cos(rotation))))
        
        return Self(upper: edge(1), lower: edge(-1)).map { center + turn * $0 }
    }
}
