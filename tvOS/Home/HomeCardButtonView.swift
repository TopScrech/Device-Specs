import SwiftUI

/// Surface of a Home screen card, brighter and larger while the card is focused
struct HomeCardButtonView<Label: View>: View {
    @Environment(\.isFocused) private var isFocused
    
    let label: Label
    let isPressed: Bool
    let isHeld: Bool
    
    private var isHighlighted: Bool {
        isFocused || isHeld
    }
    
    private var isLifted: Bool {
        isHighlighted && !isPressed
    }
    
    var body: some View {
        label
            .homeFocusSurface(isHighlighted)
            .scaleEffect(isLifted ? HomeCardMetrics.focusScale : 1)
            .animation(.smooth(duration: 0.2), value: isLifted)
    }
}
