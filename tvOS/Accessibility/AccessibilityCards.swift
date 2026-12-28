import ScrechKit

/// The accessibility groups as cards in two columns, so that values stay close to their names on a wide screen
struct AccessibilityCards: View {
    @Environment(AccessibilityVM.self) private var vm
    
    private let spacing = HomeCardMetrics.spacing
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: spacing) {
                // A navigation title would stay in place and overlap the cards while they scroll
                Text("Accessibility")
                    .largeTitle(.bold)
                    .accessibilityAddTraits(.isHeader)
                
                AccessibilitySummaryCard()
                
                HStack(alignment: .top, spacing: spacing) {
                    ForEach(vm.columns.indices, id: \.self) { index in
                        VStack(spacing: spacing) {
                            ForEach(vm.columns[index]) {
                                AccessibilityCard($0)
                            }
                        }
                        // Moves between the columns even when the rows are not next to each other
                        .focusSection()
                    }
                }
            }
        }
        .background {
            HomeBackgroundView()
        }
        .scrollClipDisabled()
    }
}

#Preview {
    NavigationStack {
        AccessibilityCards()
    }
    .environment(AccessibilityVM())
    .darkSchemePreferred()
}
