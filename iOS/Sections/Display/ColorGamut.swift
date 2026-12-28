import SwiftUI

/// Range of colors that the current display can show
enum ColorGamut {
#if os(watchOS)
    /// watchOS has no API for it, but every Apple Watch has a P3 display
    static let current = "P3"
#elseif os(macOS)
    static func name(of screen: NSScreen) -> String {
        screen.canRepresent(.p3) ? "P3" : "sRGB"
    }
#else
    static var current: String {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        
        return switch scene?.traitCollection.displayGamut {
        case .P3: "P3"
        case .SRGB: "sRGB"
        default: "Unknown"
        }
    }
#endif
}
