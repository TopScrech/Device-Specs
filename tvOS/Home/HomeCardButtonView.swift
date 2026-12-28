import SwiftUI

/// Surface of a Home screen card, brighter and larger while the card is focused
struct HomeCardButtonView<Label: View>: View {
    @Environment(\.isFocused) private var isFocused
    
    let label: Label
    let isPressed: Bool
    
    private var isLifted: Bool {
        isFocused && !isPressed
    }
    
    var body: some View {
        label
            .background(
                .primary.opacity(isFocused ? 0.24 : 0.08),
                in: .rect(cornerRadius: HomeCardMetrics.cornerRadius, style: .continuous)
            )
            .scaleEffect(isLifted ? 1.04 : 1)
            .animation(.smooth(duration: 0.2), value: isFocused)
            .animation(.smooth(duration: 0.2), value: isPressed)
    }
}
