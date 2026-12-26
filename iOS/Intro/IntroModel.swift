#if os(iOS)
import SwiftUI

/// Drawing of a device. One unit is its width in portrait, a foldable uses the width of its half
struct IntroModel {
    let size: CGSize
    
    /// Thickness compared to the proportions of an iPhone 18 Pro Max
    let depthScale: CGFloat
    
    /// Seen from the front
    let body: Path
    let screen: CGRect
    let screenCorners: RectangleCornerRadii
    
    /// Radius of the outer corners of a foldable
    var bodyCorner: CGFloat = 0
    
    /// Notch, Dynamic Island or a camera on the display
    let cutout: Path?
    
    /// Camera under the display, which can only be seen while the display is off
    var underDisplayCamera: IntroLens?
    
    /// Only drawn in the camera specs, too small to be visible in the intro
    let frontCamera: IntroLens
    
    /// Home button and earpiece around the display
    var frontDetails: [Path] = []
    let leaves: [IntroLeaf]
    let buttons: [IntroButton]
    
    /// Connectors on the edges
    let ports: [IntroPort]
    
    /// Points the callouts start from, there can be several batteries
    let anchors: [IntroStep: [IntroAnchor]]
    
    /// Labels of a phone always fit around it, others are placed next to their parts
    var hasFlexibleLabels = false
    
    /// Labels line up in columns next to the drawing, an unfolded device is too wide for the corners around it
    var hasLabelColumns: Bool {
        isFoldable
    }
    
    /// Clockwise quarter turns of the device, so it is held the same way as the real one
    var quarterTurns = 0
    
    /// Angle between each half of a foldable and a flat surface
    var bend = 0.0
    
    var isFoldable: Bool {
        leaves.count > 1
    }
    
    /// Size on the screen, once the device faces the user
    var uprightSize: CGSize {
        quarterTurns.isMultiple(of: 2) ? size : CGSize(width: size.height, height: size.width)
    }
    
    var uprightScreenSize: CGSize {
        quarterTurns.isMultiple(of: 2) ? screen.size : CGSize(width: screen.height, height: screen.width)
    }
    
    /// Area of a half with some space around it, everything for other devices
    func half(_ side: IntroLeafSide) -> Path {
        let area = CGRect(origin: .zero, size: size).insetBy(dx: -0.1, dy: -0.1)
        
        return switch side {
        case .whole: Path(area)
        case .left: Path(area.divided(atDistance: area.width / 2, from: .minXEdge).slice)
        case .right: Path(area.divided(atDistance: area.width / 2, from: .minXEdge).remainder)
        }
    }
    
    func screenShape(cornerScale: CGFloat = 1) -> Path {
        IntroShape.rounded(screen, corners: screenCorners.scaled(by: cornerScale))
    }
    
    /// Turns content upright around a point, regardless of how the device is held
    func upright(around center: CGPoint) -> CGAffineTransform {
        CGAffineTransform(translationX: center.x, y: center.y)
            .rotated(by: -Double(quarterTurns) * .pi / 2)
    }
}
#endif
