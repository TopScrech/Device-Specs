import SwiftUI

/// Replaces the system card style, which has a fixed corner radius
struct HomeCardButtonStyle: ButtonStyle {
    /// Keeps the card lifted without the focus
    var isHeld = false
    
    func makeBody(configuration: Configuration) -> some View {
        HomeCardButtonView(label: configuration.label, isPressed: configuration.isPressed, isHeld: isHeld)
    }
}
