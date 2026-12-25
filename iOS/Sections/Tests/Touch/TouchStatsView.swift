import ScrechKit

struct TouchStatsView: View {
    let progress: Double
    let isComplete: Bool
    
    var body: some View {
        VStack {
            // Rounded down, so that 100% is only shown when nothing is left
            Text(progress, format: .percent.precision(.fractionLength(0)).rounded(rule: .down))
                .largeTitle(.bold)
            
            Text(isComplete ? "Every square responds to touch" : "Drag your fingers over every square")
                .secondary()
                .multilineTextAlignment(.center)
        }
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TouchStatsView(progress: 0.4, isComplete: false)
        .padding()
        .darkSchemePreferred()
}
