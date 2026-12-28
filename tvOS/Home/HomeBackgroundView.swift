import SwiftUI

/// Opaque background shared by the Home screen and the pages that grow out of its tiles
struct HomeBackgroundView: View {
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        Color(white: colorScheme == .dark ? 0 : 0.95)
            .ignoresSafeArea()
    }
}
