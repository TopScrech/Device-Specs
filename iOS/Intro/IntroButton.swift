#if os(iOS)
import SwiftUI

/// Hardware button, a pill lying on an edge of the device
struct IntroButton {
    let edge: IntroEdge
    let leaf: IntroLeafSide
    
    /// Outline on the edge: x goes along the edge, y is the elevation
    let shape: Path
    
    /// Distance it sticks out of the edge
    let height: CGFloat
    
    /// Outline of the touch surface, only Camera Control has it
    let inset: Path?
    
    init(edge: IntroEdge, leaf: IntroLeafSide = .whole, start: CGFloat, length: CGFloat, isCameraControl: Bool = false) {
        let width: CGFloat = 0.03
        let bounds = CGRect(x: start, y: -(IntroHousing.depth + width) / 2, width: length, height: width)
        
        self.edge = edge
        self.leaf = leaf
        shape = Self.pill(bounds)
        
        // Camera Control is almost flush with the frame, unlike the others
        height = isCameraControl ? 0.002 : 0.008
        inset = isCameraControl ? Self.pill(bounds.insetBy(dx: 0.008, dy: 0.008)) : nil
    }
    
    private static func pill(_ bounds: CGRect) -> Path {
        Path(roundedRect: bounds, cornerRadius: min(bounds.width, bounds.height) / 2)
    }
}
#endif
