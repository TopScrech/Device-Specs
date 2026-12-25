import SwiftUI

extension View {
    func homeSurface() -> some View {
        background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: HomeCardMetrics.cornerRadius, style: .continuous))
    }
}
