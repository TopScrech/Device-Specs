#if !os(tvOS)
import SwiftUI

extension View {
    func homeSurface(cornerRadius: Double = HomeCardMetrics.cornerRadius) -> some View {
        background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: cornerRadius, style: .continuous))
    }
}
#endif
