import ScrechKit

/// Only the buttons take touches, squares below them can be reached by dragging from the outside
struct TouchStatsView: View {
    let progress: Double
    let isComplete: Bool
    let reset: () -> Void
    let close: () -> Void
    
    var body: some View {
        VStack {
            // Rounded down, so that 100% is only shown when nothing is left
            Text(progress, format: .percent.precision(.fractionLength(0)).rounded(rule: .down))
                .title2(.bold)
                .monospacedDigit()
                .allowsHitTesting(false)
            
            Text(isComplete ? "Every square responds to touch" : "Drag your fingers over every square")
                .footnote()
                .multilineTextAlignment(.center)
                .allowsHitTesting(false)
            
            HStack {
                Button("Reset", systemImage: "arrow.counterclockwise", action: reset)
                
                Button("Close", systemImage: "xmark", action: close)
            }
            .labelStyle(.iconOnly)
            .controlSize(.small)
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 24)
                .fill(.black.opacity(0.7))
                .allowsHitTesting(false)
        }
        .padding()
    }
}

#Preview {
    TouchStatsView(progress: 0.4, isComplete: false) {} close: {}
        .darkSchemePreferred()
}
