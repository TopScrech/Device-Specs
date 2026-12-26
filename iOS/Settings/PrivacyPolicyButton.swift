import ScrechKit
import SafariCover

struct PrivacyPolicyButton: View {
    @State private var safariCover = false
    
    var body: some View {
        Button("Privacy Policy", systemImage: "text.document") {
            safariCover = true
        }
        .foregroundStyle(.foreground)
        .safariCover($safariCover, url: "https://topscrech.dev/device-specs-privacy.pdf")
    }
}

#Preview {
    List {
        PrivacyPolicyButton()
    }
    .darkSchemePreferred()
}
