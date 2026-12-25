import SwiftUI

extension Path {
    /// Points along the outline, curves are split into short lines
    var sampledPoints: [CGPoint] {
        var points: [CGPoint] = []
        var current = CGPoint.zero
        let steps = 4
        
        forEach { element in
            switch element {
            case .move(let end), .line(let end):
                points.append(end)
                current = end
                
            case .quadCurve(let end, let control):
                let start = current
                
                points += (1...steps).map {
                    let t = Double($0) / Double(steps)
                    let a = (1 - t) * (1 - t), b = 2 * t * (1 - t), c = t * t
                    
                    return CGPoint(
                        x: a * start.x + b * control.x + c * end.x,
                        y: a * start.y + b * control.y + c * end.y
                    )
                }
                
                current = end
                
            case .curve(let end, let control1, let control2):
                let start = current
                
                points += (1...steps).map {
                    let t = Double($0) / Double(steps)
                    let u = 1 - t
                    let a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t
                    
                    return CGPoint(
                        x: a * start.x + b * control1.x + c * control2.x + d * end.x,
                        y: a * start.y + b * control1.y + c * control2.y + d * end.y
                    )
                }
                
                current = end
                
            case .closeSubpath:
                break
            }
        }
        
        return points
    }
}
