#if os(iOS)
import SwiftUI

extension Path {
    /// Moves every point separately, which is precise enough for curves as small as the corners of a device
    func projected(_ projection: ProjectionTransform) -> Path {
        var path = Path()
        
        forEach { element in
            switch element {
            case .move(let point):
                path.move(to: point.applying(projection))
                
            case .line(let point):
                path.addLine(to: point.applying(projection))
                
            case .quadCurve(let point, let control):
                path.addQuadCurve(to: point.applying(projection), control: control.applying(projection))
                
            case .curve(let point, let control1, let control2):
                path.addCurve(
                    to: point.applying(projection),
                    control1: control1.applying(projection),
                    control2: control2.applying(projection)
                )
                
            case .closeSubpath:
                path.closeSubpath()
            }
        }
        
        return path
    }
}
#endif
