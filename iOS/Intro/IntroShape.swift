#if os(iOS)
import SwiftUI

/// Builds paths in the units of a device
enum IntroShape {
    static func rounded(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, corner: CGFloat) -> Path {
        rounded(CGRect(x: x, y: y, width: width, height: height), corner: corner)
    }
    
    static func rounded(_ rect: CGRect, corner: CGFloat) -> Path {
        Path(roundedRect: rect, cornerRadius: corner, style: .continuous)
    }
    
    static func rounded(_ rect: CGRect, corners: RectangleCornerRadii) -> Path {
        Path(roundedRect: rect, cornerRadii: corners, style: .continuous)
    }
    
    static func circle(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
    
    static func polygon(_ points: [CGPoint], corner: CGFloat) -> Path {
        var path = Path()
        
        guard let first = points.first, let last = points.last else {
            return path
        }
        
        path.move(to: CGPoint(x: (first.x + last.x) / 2, y: (first.y + last.y) / 2))
        
        for (index, point) in points.enumerated() {
            path.addArc(tangent1End: point, tangent2End: points[(index + 1) % points.count], radius: corner)
        }
        
        path.closeSubpath()
        
        return path
    }
}

extension RectangleCornerRadii {
    init(_ radius: CGFloat) {
        self.init(topLeading: radius, bottomLeading: radius, bottomTrailing: radius, topTrailing: radius)
    }
    
    func adding(_ value: CGFloat) -> RectangleCornerRadii {
        RectangleCornerRadii(
            topLeading: topLeading + value,
            bottomLeading: bottomLeading + value,
            bottomTrailing: bottomTrailing + value,
            topTrailing: topTrailing + value
        )
    }
    
    func scaled(by value: CGFloat) -> RectangleCornerRadii {
        RectangleCornerRadii(
            topLeading: topLeading * value,
            bottomLeading: bottomLeading * value,
            bottomTrailing: bottomTrailing * value,
            topTrailing: topTrailing * value
        )
    }
}
#endif
