import SwiftUI

struct SpeedTestRouteLine: View {
    var body: some View {
        Capsule()
            .fill(.quaternary)
            .frame(height: 2)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }
}
