#if os(iOS)
import SwiftUI

/// Back of the device, seen from behind
struct IntroHousing {
    static let depth: CGFloat = 0.07
    
    let body: Path
    
    /// Space for the internals
    let cavity: Path
    var camera: IntroCamera?
    
    /// Magnets inside and a ring outside
    var magSafe: IntroMagSafe?
    
    /// Wireless charging without magnets
    var coil: [Path] = []
    
    /// Outlines on the surface, such as the glass of an iPhone 18 Pro
    var details: [Path] = []
    
    /// Smart Connector on the back of an iPad
    var contacts: [Path] = []
    
    /// Outer display of a foldable
    var coverScreen: Path?
}
#endif
