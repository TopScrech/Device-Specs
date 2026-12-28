#if !os(tvOS)
import SwiftUI

extension View {
    func homeSurface(cornerRadius: Double = HomeCardMetrics.cornerRadius) -> some View {
#if os(visionOS)
        // An opaque color would hide the glass of the window
        background(.regularMaterial, in: .rect(cornerRadius: cornerRadius, style: .continuous))
#else
        background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: cornerRadius, style: .continuous))
#endif
    }
}
#endif
