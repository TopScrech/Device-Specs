import SwiftUI

extension View {
    func homeCard() -> some View {
        frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding()
            .homeSurface()
            .contentShape(.rect(cornerRadius: HomeCardMetrics.cornerRadius, style: .continuous))
    }
}
