import SwiftUI

extension View {
    func homeCard(cornerRadius: Double = HomeCardMetrics.cornerRadius) -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding()
            .homeSurface(cornerRadius: cornerRadius)
            .contentShape(.rect(cornerRadius: cornerRadius, style: .continuous))
    }
}
