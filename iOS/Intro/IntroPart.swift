#if os(iOS)
import SwiftUI

/// A solid block of the internals
struct IntroPart {
    let shape: Path
    let bottom: CGFloat
    let top: CGFloat
    
    /// Lights up together with the callout
    var step: IntroStep?
    var lineOpacity = 0.85
    var lineWidth: CGFloat = 1
}
#endif
