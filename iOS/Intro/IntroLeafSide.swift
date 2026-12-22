#if os(iOS)
import CoreGraphics

/// Part of a device as seen from the front, only a foldable has two halves
enum IntroLeafSide {
    case whole, left, right
    
    /// Direction from the hinge
    var sign: CGFloat {
        switch self {
        case .whole: 0
        case .left: -1
        case .right: 1
        }
    }
}
#endif
