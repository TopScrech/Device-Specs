import SwiftUI

extension View {
    func homeFocusSurface(_ isHighlighted: Bool) -> some View {
        background(
            .primary.opacity(isHighlighted ? 0.24 : 0.08),
            in: .rect(cornerRadius: HomeCardMetrics.cornerRadius, style: .continuous)
        )
        .animation(.smooth(duration: 0.2), value: isHighlighted)
    }
}
