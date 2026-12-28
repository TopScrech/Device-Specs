import ScrechKit

struct AccessibilityCard: View {
    private let group: AccessibilityGroup
    
    init(_ group: AccessibilityGroup) {
        self.group = group
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(group.title)
                .footnote(.semibold)
                .secondary()
                .padding(.horizontal, HomeCardMetrics.padding)
                .accessibilityAddTraits(.isHeader)
            
            VStack(spacing: 0) {
                ForEach(group.params) {
                    AccessibilityRow($0)
                }
            }
            .padding(AccessibilityRow.inset)
            .homeFocusSurface(false)
        }
    }
}

#Preview {
    AccessibilityCard(
        .init("Speech", params: [
            .init("VoiceOver", icon: "voiceover", isEnabled: true),
            .init("Speak Screen", icon: "speaker.wave.2.bubble", isEnabled: false)
        ])
    )
    .darkSchemePreferred()
}
