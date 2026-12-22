import simd

/// Proportions of Apple Vision Pro measured on Apple product photos
/// The width of the headset is 1, x points to the right and y up, seen from the front
enum VisionIntroBlueprint {
    /// Radius of the wrap around the face
    private static let wrapRadius: Float = 0.84
    private static let columns = 72
    
    /// Right half of the silhouette, from the top centre to the nose
    private static let profile: [SIMD2<Float>] = [
        SIMD2(0, 0.276),
        SIMD2(0.08, 0.275),
        SIMD2(0.16, 0.268),
        SIMD2(0.24, 0.253),
        SIMD2(0.31, 0.229),
        SIMD2(0.375, 0.192),
        SIMD2(0.43, 0.14),
        SIMD2(0.47, 0.075),
        SIMD2(0.492, 0.01),
        SIMD2(0.5, -0.05),
        SIMD2(0.494, -0.108),
        SIMD2(0.473, -0.165),
        SIMD2(0.436, -0.212),
        SIMD2(0.385, -0.247),
        SIMD2(0.325, -0.268),
        SIMD2(0.265, -0.271),
        SIMD2(0.21, -0.256),
        SIMD2(0.155, -0.226),
        SIMD2(0.105, -0.19),
        SIMD2(0.055, -0.16),
        SIMD2(0, -0.148)
    ]
    
    static let outline = makeOutline()
    
    static let displayCenters = [SIMD2<Float>(-0.207, -0.055), SIMD2<Float>(0.207, -0.055)]
    static let lensRadius = SIMD2<Float>(0.122, 0.1)
    
    static let chipCenter = SIMD2<Float>(-0.128, 0.09)
    static let coprocessorCenter = SIMD2<Float>(0.128, 0.09)
    static let memoryCenter = SIMD2<Float>(-0.228, 0.115)
    static let storageCenter = SIMD2<Float>(-0.128, 0.005)
    static let fanCenters = [SIMD2<Float>(-0.325, -0.075), SIMD2<Float>(0.325, -0.075)]
    
    /// Wraps a flat point around the face
    static func bend(_ point: SIMD3<Float>) -> SIMD3<Float> {
        let x = min(abs(point.x), wrapRadius * 0.98)
        let wrap = (wrapRadius * wrapRadius - x * x).squareRoot() - wrapRadius
        
        return SIMD3(point.x, point.y, point.z + wrap - 0.35 * point.y * point.y)
    }
    
    /// Height of an edge of a contour at a given x
    static func height(of edge: [SIMD2<Float>], at x: Float) -> Float {
        guard
            let index = edge.firstIndex(where: { $0.x >= x }),
            index > 0
        else {
            return edge.first?.y ?? 0
        }
        
        let start = edge[index - 1]
        let end = edge[index]
        let progress = (x - start.x) / max(end.x - start.x, 1e-6)
        
        return start.y + (end.y - start.y) * progress
    }
    
    private static func makeOutline() -> VisionIntroContour {
        let right = smooth(profile)
        let widest = right.indices.max { right[$0].x < right[$1].x } ?? 0
        
        let top = Array(right[...widest])
        let bottom = Array(right[widest...].reversed())
        let width = right[widest].x
        
        func edge(_ half: [SIMD2<Float>]) -> [SIMD2<Float>] {
            (0...columns).map {
                // Columns get denser towards the sides, where the outline turns vertical
                let x = -cos(Float.pi * Float($0) / Float(columns)) * width
                
                return SIMD2(x, height(of: half, at: min(abs(x), width)))
            }
        }
        
        return VisionIntroContour(upper: edge(top), lower: edge(bottom))
    }
    
    /// Catmull-Rom spline through the profile, mirrored at both ends
    private static func smooth(_ points: [SIMD2<Float>]) -> [SIMD2<Float>] {
        func point(_ index: Int) -> SIMD2<Float> {
            if index < 0 {
                return points[-index] * SIMD2(-1, 1)
            }
            
            if index >= points.count {
                return points[2 * points.count - 2 - index] * SIMD2(-1, 1)
            }
            
            return points[index]
        }
        
        let steps = 16
        
        let spline = (0..<points.count - 1).flatMap { index in
            (0..<steps).map { step -> SIMD2<Float> in
                let t = Float(step) / Float(steps)
                let p0 = point(index - 1)
                let p1 = point(index)
                let p2 = point(index + 1)
                let p3 = point(index + 2)
                
                let linear = (p2 - p0) * t
                let quadratic = (2 * p0 - 5 * p1 + 4 * p2 - p3) * (t * t)
                let cubic = (3 * p1 - 3 * p2 + p3 - p0) * (t * t * t)
                
                return (2 * p1 + linear + quadratic + cubic) / 2
            }
        }
        
        return spline + [points[points.count - 1]]
    }
}
