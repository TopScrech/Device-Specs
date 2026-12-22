#if os(iOS)
import SwiftUI

/// MagSafe has the same size on every iPhone, its tail points down
struct IntroMagSafe {
    /// Millimeters from the center to the edge of the ring and to the end of the tail
    static let radius: CGFloat = 27.3
    static let tail: CGFloat = 50
    
    // Outside, flat marks on the back glass
    let ring: Path
    let bar: Path
    
    // Inside, a tray with magnets
    let tray: Path
    let trayHole: Path
    let magnets: [Path]
    
    /// - Parameter scale: Units of the device per millimeter
    init(center: CGPoint, scale: CGFloat) {
        // The shapes below are drawn around zero for a width of 78 mm
        let transform = CGAffineTransform(translationX: center.x, y: center.y).scaledBy(x: 78 * scale, y: 78 * scale)
        let count = 20
        let step = 2 * Double.pi / Double(count)
        
        let magnets = (0..<count).map { Self.magnet(from: Double($0) * step, to: Double($0 + 1) * step) } + [
            Self.tailMagnet(from: 0.425, to: 0.47, roundedEnd: .top),
            Self.tailMagnet(from: 0.49, to: 0.61, roundedEnd: .bottom)
        ]
        
        ring = Self.circle(0.35).subtracting(Self.circle(0.28)).applying(transform)
        bar = Self.capsule(from: 0.385, to: 0.64, width: 0.115).applying(transform)
        tray = Self.trayOutline(radius: 0.375, neckWidth: 0.135, end: 0.64).applying(transform)
        trayHole = Self.circle(0.25).applying(transform)
        self.magnets = magnets.map { $0.applying(transform) }
    }
    
    private static func circle(_ radius: CGFloat) -> Path {
        IntroShape.circle(.zero, radius)
    }
    
    private static func capsule(from start: CGFloat, to end: CGFloat, width: CGFloat) -> Path {
        Path(
            roundedRect: CGRect(x: -width / 2, y: start, width: width, height: end - start),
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
        
        return IntroShape.polygon(corners, corner: 0.012)
    }
    
    private static func tailMagnet(from start: CGFloat, to end: CGFloat, roundedEnd: VerticalEdge) -> Path {
        let width: CGFloat = 0.08
        let round = width / 2
        let small: CGFloat = 0.01
        let top = roundedEnd == .top ? round : small
        let bottom = roundedEnd == .bottom ? round : small
        
        return Path(
            roundedRect: CGRect(x: -width / 2, y: start, width: width, height: end - start),
            cornerRadii: RectangleCornerRadii(topLeading: top, bottomLeading: bottom, bottomTrailing: bottom, topTrailing: top)
        )
    }
    
    private static func trayOutline(radius: CGFloat, neckWidth: CGFloat, end: CGFloat) -> Path {
        let half = neckWidth / 2
        let neckAngle = 0.42
        let neckY = radius + 0.04
        let bendY = radius - 0.01
        
        var path = Path()
        
        path.addArc(
            center: .zero,
            radius: radius,
            startAngle: .radians(.pi / 2 + neckAngle),
            endAngle: .radians(.pi / 2 - neckAngle),
            clockwise: false
        )
        
        path.addQuadCurve(to: CGPoint(x: half, y: neckY), control: CGPoint(x: half, y: bendY))
        
        path.addArc(
            center: CGPoint(x: 0, y: end - half),
            radius: half,
            startAngle: .zero,
            endAngle: .radians(.pi),
            clockwise: false
        )
        
        path.addLine(to: CGPoint(x: -half, y: neckY))
        path.addQuadCurve(to: point(radius, -neckAngle), control: CGPoint(x: -half, y: bendY))
        path.closeSubpath()
        
        return path
    }
    
    private static func point(_ radius: CGFloat, _ angle: Double) -> CGPoint {
        CGPoint(x: radius * sin(angle), y: radius * cos(angle))
    }
}
#endif
