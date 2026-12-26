import ScrechKit

/// How many of the settings are turned on
struct AccessibilitySummary: View {
    let enabledCount: Int
    let totalCount: Int
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Turned on")
                .footnote(.semibold)
                .secondary()
            
            Text("\(enabledCount) of \(totalCount)")
                .largeTitle(.bold)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        AccessibilitySummary(enabledCount: 3, totalCount: 20)
    }
    .darkSchemePreferred()
}
