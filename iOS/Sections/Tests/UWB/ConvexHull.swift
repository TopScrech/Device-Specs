import SwiftUI

enum ConvexHull {
    /// Outline around all points, built with the monotone chain algorithm
    static func path(around points: [CGPoint]) -> Path {
        let sorted = points.sorted { ($0.x, $0.y) < ($1.x, $1.y) }
        let outline = halfOutline(sorted) + halfOutline(sorted.reversed())
        
        var path = Path()
        path.addLines(outline)
        path.closeSubpath()
        return path
    }
    
    private static func halfOutline(_ points: [CGPoint]) -> [CGPoint] {
        var outline: [CGPoint] = []
        
        for point in points {
            while let last = outline.last, let previous = outline.dropLast().last,
                  turn(previous, last, point) <= 0 {
                outline.removeLast()
            }
            
            outline.append(point)
        }
        
        // The last point starts the other half
        return outline.dropLast()
    }
    
    private static func turn(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Double {
        (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
    }
}
