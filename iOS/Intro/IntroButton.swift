#if os(iOS)
import SwiftUI

/// Hardware button, a pill lying on an edge of the phone
struct IntroButton {
    /// Outline on the edge: x goes along the length of the phone, y is the elevation
    let shape: Path
    
    /// Distance it sticks out of the edge
    let height: CGFloat
    
    /// Outline of the touch surface, only Camera Control has it
    let inset: Path?
    
    init(start: CGFloat, length: CGFloat, height: CGFloat = 0.008, hasInset: Bool = false) {
        let width: CGFloat = 0.03
        let bounds = CGRect(x: start, y: -(IntroBlueprint.housingDepth + width) / 2, width: length, height: width)
        
        shape = Self.pill(bounds)
        self.height = height
        inset = hasInset ? Self.pill(bounds.insetBy(dx: 0.008, dy: 0.008)) : nil
    }
    
    private static func pill(_ bounds: CGRect) -> Path {
        Path(roundedRect: bounds, cornerRadius: bounds.height / 2)
    }
}
#endif
