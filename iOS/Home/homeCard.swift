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
            .contentShape(.rect(cornerRadius: cornerRadius, style: .continuous))
#endif
    }
}
