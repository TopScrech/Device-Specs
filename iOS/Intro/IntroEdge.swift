#if os(iOS)
import CoreGraphics

/// Edge of the device as seen from behind
enum IntroEdge {
    case left, right, top, bottom
    
    /// Direction out of the device in space (x right, y up from the front)
    var normal: SIMD3<Double> {
        switch self {
        case .left: [1, 0, 0]
        case .right: [-1, 0, 0]
        case .top: [0, 1, 0]
        case .bottom: [0, -1, 0]
        }
    }
    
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
