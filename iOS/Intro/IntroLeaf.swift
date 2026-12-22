#if os(iOS)
import SwiftUI

/// Everything that moves together, a foldable consists of two of them
struct IntroLeaf {
    let side: IntroLeafSide
    
    /// Seen from the front
    let body: Path
    let screen: Path
    let internals: IntroInternals
    
    /// Seen from behind
    let housing: IntroHousing
}
#endif
