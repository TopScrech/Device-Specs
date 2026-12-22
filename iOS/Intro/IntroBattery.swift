#if os(iOS)
import SwiftUI

struct IntroBattery {
    static let bottom: CGFloat = -0.025
    static let top: CGFloat = 0.05
    
    let body: Path
    
    /// Area filled with the charge
    let cell: Path
}
#endif
