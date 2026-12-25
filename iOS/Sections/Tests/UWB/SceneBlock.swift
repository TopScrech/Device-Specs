import SwiftUI
import simd

/// A convex shape extruded between two depths
struct SceneBlock {
    let points: [SIMD3<Double>]
    
    init(_ path: Path, from start: Double, to end: Double) {
        self.init(path.sampledPoints, from: start, to: end)
    }
    
    init(_ outline: [CGPoint], from start: Double, to end: Double) {
        points = [start, end].flatMap { depth in
            outline.map { SIMD3(Double($0.x), Double($0.y), depth) }
        }
    }
}
