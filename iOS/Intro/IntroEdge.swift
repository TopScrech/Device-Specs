#if os(iOS)
import CoreGraphics

/// Edge of the device as seen from behind
enum IntroEdge: CaseIterable {
    case left, right, top, bottom
    
    /// Point on a plane parallel to the edge
    func point(along position: CGFloat, height: CGFloat, in size: CGSize) -> CGPoint {
        switch self {
        case .left: CGPoint(x: -height, y: position)
        case .right: CGPoint(x: size.width + height, y: position)
        case .top: CGPoint(x: position, y: -height)
        case .bottom: CGPoint(x: position, y: size.height + height)
        }
    }
}
#endif
