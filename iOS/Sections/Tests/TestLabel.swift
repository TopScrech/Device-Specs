import ScrechKit

/// Tile of a test, with a colored icon while the test is active or passed
struct TestLabel: View {
    private let title: LocalizedStringKey
    private let icon: String
    private let detail: LocalizedStringKey?
    private let tint: Color?
    
    init(
        _ title: LocalizedStringKey,
        icon: String,
        detail: LocalizedStringKey? = nil,
        tint: Color? = nil
    ) {
        self.title = title
        self.icon = icon
        self.detail = detail
        self.tint = tint
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Image(systemName: icon)
                .title()
                .foregroundStyle(tint.map(AnyShapeStyle.init) ?? AnyShapeStyle(.secondary))
                .contentTransition(.symbolEffect(.replace, options: .speed(2)))
                .accessibilityHidden(true)
            
            Spacer(minLength: 16)
            
            Text(title)
                .title3(.bold)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            
            if let detail {
                Text(detail)
                    .footnote()
                    .secondary()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .multilineTextAlignment(.leading)
        .homeCard()
    }
}

#Preview {
    TestGrid {
        TestLabel("Camera", icon: "camera")
        
        TestLabel("Flashlight", icon: "flashlight.on.fill", tint: .yellow)
        
        TestLabel("Ultra Wideband", icon: "location.viewfinder", detail: "Unsupported")
    }
    .padding()
    .background(Color(.systemGroupedBackground))
    .darkSchemePreferred()
}
