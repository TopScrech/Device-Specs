import SwiftUI

/// Highlights the focused row, as the system draws no focus on rows without an action
struct FocusableRow: ViewModifier {
    @FocusState private var isFocused: Bool
    
    func body(content: Content) -> some View {
        content
            .focusable()
            .focused($isFocused)
            .listRowBackground(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.primary.opacity(isFocused ? 0.24 : 0))
                    .animation(.smooth(duration: 0.2), value: isFocused)
            )
    }
}
