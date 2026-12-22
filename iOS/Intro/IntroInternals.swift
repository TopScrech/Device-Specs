#if os(iOS)
import SwiftUI

/// Logic boards, batteries and speakers, seen from the front
struct IntroInternals {
    /// Drawn in this order, so parts further from the user come first
    var parts: [IntroPart] = []
    var batteries: [IntroBattery] = []
    
    /// Lid of the processor, its name is printed on it
    var lid: CGRect?
    static let lidElevation: CGFloat = 0.06
    
    mutating func addPassives(_ centers: [(CGFloat, CGFloat)], scale: CGFloat = 1) {
        parts += centers.map {
            IntroPart(
                shape: IntroShape.rounded(
                    $0.0 - 0.012 * scale,
                    $0.1,
                    0.024 * scale,
                    0.036 * scale,
                    corner: 0.004 * scale
                ),
                bottom: 0,
                top: 0.012,
                lineOpacity: 0.4,
                lineWidth: 0.6
            )
        }
    }
    
    mutating func addProcessor(_ package: CGRect, lidInset: CGFloat) {
        let lid = package.insetBy(dx: lidInset, dy: lidInset)
        
        parts += [
            IntroPart(shape: IntroShape.rounded(package, corner: lidInset), bottom: 0, top: 0.03, step: .processor),
            IntroPart(shape: IntroShape.rounded(lid, corner: lidInset * 0.75), bottom: 0.03, top: Self.lidElevation, step: .processor)
        ]
        
        self.lid = lid
    }
    
    mutating func addChip(_ rect: CGRect, step: IntroStep, corner: CGFloat = 0.015) {
        parts.append(IntroPart(shape: IntroShape.rounded(rect, corner: corner), bottom: 0, top: 0.035, step: step))
    }
    
    /// Shields, connectors and speakers without a callout
    mutating func addBlock(_ rect: CGRect, corner: CGFloat = 0.015, top: CGFloat = 0.028) {
        parts.append(IntroPart(shape: IntroShape.rounded(rect, corner: corner), bottom: 0, top: top, lineOpacity: 0.55))
    }
    
    mutating func addBoard(_ shape: Path) {
        parts.append(IntroPart(shape: shape, bottom: -0.025, top: 0))
    }
    
    mutating func addBattery(_ rect: CGRect, corner: CGFloat, inset: CGFloat) {
        batteries.append(IntroBattery(
            body: IntroShape.rounded(rect, corner: corner),
            cell: IntroShape.rounded(rect.insetBy(dx: inset, dy: inset), corner: corner - inset * 0.6)
        ))
    }
}
#endif
