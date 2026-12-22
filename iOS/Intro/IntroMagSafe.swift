#if os(iOS)
import SwiftUI

/// MagSafe shapes in phone units, the ring sits in the middle of the back with its tail pointing down
enum IntroMagSafe {
    static let center = CGPoint(x: 0.5, y: 1.1)
    
    // Outside, flat marks on the back glass
    static let ring = circle(0.35).subtracting(circle(0.28))
    static let bar = capsule(from: 0.385, to: 0.64, width: 0.115)
    
    // Inside, a tray with magnets
    static let tray = trayOutline(radius: 0.375, neckWidth: 0.135, end: 0.64)
    static let trayHole = circle(0.25)
    
    static let magnets: [Path] = {
        let count = 20
        let step = 2 * Double.pi / Double(count)
        let ring = (0..<count).map { magnet(from: Double($0) * step, to: Double($0 + 1) * step) }
        
        return ring + [
            tailMagnet(from: 0.425, to: 0.47, roundedEnd: .top),
            tailMagnet(from: 0.49, to: 0.61, roundedEnd: .bottom)
        ]
    }()
    
    private static func circle(_ radius: CGFloat) -> Path {
        IntroBlueprint.circle(center, radius)
    }
    
    private static func capsule(from start: CGFloat, to end: CGFloat, width: CGFloat) -> Path {
        Path(
            roundedRect: CGRect(x: center.x - width / 2, y: center.y + start, width: width, height: end - start),
            cornerRadius: width / 2
        )
    }
    
    /// Angles are counted from the tail, so it points between two magnets
    private static func magnet(from start: Double, to end: Double) -> Path {
        let inner: CGFloat = 0.273
        let outer: CGFloat = 0.352
        let halfGap: CGFloat = 0.01
        
        // The gap has the same width along the whole edge
        let corners = [
            point(outer, start + halfGap / outer),
            point(outer, end - halfGap / outer),
            point(inner, end - halfGap / inner),
            point(inner, start + halfGap / inner)
        ]
        
        return IntroBlueprint.polygon(corners, corner: 0.012)
    }
    
    private static func tailMagnet(from start: CGFloat, to end: CGFloat, roundedEnd: VerticalEdge) -> Path {
        let width: CGFloat = 0.08
        let round = width / 2
        let small: CGFloat = 0.01
        let top = roundedEnd == .top ? round : small
        let bottom = roundedEnd == .bottom ? round : small
        
        return Path(
            roundedRect: CGRect(x: center.x - width / 2, y: center.y + start, width: width, height: end - start),
            cornerRadii: RectangleCornerRadii(topLeading: top, bottomLeading: bottom, bottomTrailing: bottom, topTrailing: top)
        )
    }
    
    private static func trayOutline(radius: CGFloat, neckWidth: CGFloat, end: CGFloat) -> Path {
        let half = neckWidth / 2
        let neckAngle = 0.42
        let neckY = center.y + radius + 0.04
        let bendY = center.y + radius - 0.01
        
        var path = Path()
        
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .radians(.pi / 2 + neckAngle),
            endAngle: .radians(.pi / 2 - neckAngle),
            clockwise: false
        )
        
        path.addQuadCurve(to: CGPoint(x: center.x + half, y: neckY), control: CGPoint(x: center.x + half, y: bendY))
        
        path.addArc(
            center: CGPoint(x: center.x, y: center.y + end - half),
            radius: half,
            startAngle: .zero,
            endAngle: .radians(.pi),
            clockwise: false
        )
        
        path.addLine(to: CGPoint(x: center.x - half, y: neckY))
        path.addQuadCurve(to: point(radius, -neckAngle), control: CGPoint(x: center.x - half, y: bendY))
        path.closeSubpath()
        
        return path
    }
    
    private static func point(_ radius: CGFloat, _ angle: Double) -> CGPoint {
        CGPoint(x: center.x + radius * sin(angle), y: center.y + radius * cos(angle))
    }
}
#endif
