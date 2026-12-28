import SwiftUI

extension View {
    func homeCard(cornerRadius: Double = HomeCardMetrics.cornerRadius) -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
#if os(tvOS)
            // HomeCardButtonStyle draws the surface and the focus effect
            .padding(HomeCardMetrics.padding)
#else
            .padding()
            .homeSurface(cornerRadius: cornerRadius)
#if os(visionOS)
            // The highlight of a card that is looked at follows its corners
            .contentShape([.interaction, .hoverEffect], .rect(cornerRadius: cornerRadius, style: .continuous))
#else
            .contentShape(.rect(cornerRadius: cornerRadius, style: .continuous))
#endif
#endif
    }
}
