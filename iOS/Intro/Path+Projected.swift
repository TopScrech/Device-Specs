#if os(iOS)
import SwiftUI

extension Path {
    func projected(_ projection: ProjectionTransform) -> Path {
        mapped {
            $0.applying(projection)
        }
    }
    
    /// Moves every point separately, which is precise enough for curves as small as the corners of a device.
    /// Lines are split at the given horizontal positions, so they can follow a bend
    func mapped(splitAt positions: [CGFloat] = [], _ transform: (CGPoint) -> CGPoint) -> Path {
        var path = Path()
        var start = CGPoint.zero
        var current = CGPoint.zero
        
        func addLine(to point: CGPoint) {
            let length = point.x - current.x
            
            let splits = positions
                .map { ($0 - current.x) / length }
                .filter { $0 > 0 && $0 < 1 }
                .sorted()
            
            for progress in splits {
                path.addLine(to: transform(CGPoint(
                    x: current.x + length * progress,
                    y: current.y + (point.y - current.y) * progress
                )))
            }
            
            path.addLine(to: transform(point))
            current = point
        }
        
        forEach { element in
            switch element {
            case .move(let point):
                path.move(to: transform(point))
                start = point
                current = point
                
            case .line(let point):
                addLine(to: point)
                
            case .quadCurve(let point, let control):
                path.addQuadCurve(to: transform(point), control: transform(control))
                current = point
                
            case .curve(let point, let control1, let control2):
                path.addCurve(to: transform(point), control1: transform(control1), control2: transform(control2))
                current = point
                
            case .closeSubpath:
                if current != start {
                    addLine(to: start)
                }
                
                path.closeSubpath()
            }
        }
        
        return path
    }
}
#endif
