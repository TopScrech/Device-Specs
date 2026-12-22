#if os(iOS)
import CoreGraphics

/// Edges of the back housing as seen from behind, mirrored for a user looking at the display
enum IntroButtonSide: CaseIterable {
    /// Side button and Camera Control
    case power
    
    /// Action button and volume
    case volume
    
    /// Position of the edge across the width of the phone
    var x: CGFloat {
        switch self {
        case .power: 0
        case .volume: 1
        }
    }
    
    /// Direction pointing away from the phone
    var outward: CGFloat {
        switch self {
        case .power: -1
        case .volume: 1
        }
    }
}
#endif
