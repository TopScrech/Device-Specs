import ScrechKit

struct HeartRateReadoutView: View {
    /// Beats per minute, missing until the first measurement
    let heartRate: Double?
    let isRunning: Bool
    
    var body: some View {
        HStack {
            Image(systemName: "heart.fill")
                .title()
                .foregroundStyle(.red)
                .symbolEffect(.pulse, isActive: isRunning)
                .accessibilityHidden(true)
            
            if let heartRate {
                Text(heartRate, format: .number.precision(.fractionLength(0)))
                    .largeTitle(.bold)
                    .monospacedDigit()
                    .contentTransition(.numericText(value: heartRate))
                    .animation(.default, value: heartRate)
            } else {
                Text(verbatim: "--")
                    .largeTitle(.bold)
                    .secondary()
            }
            
            Text(verbatim: "BPM")
                .footnote()
                .secondary()
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack {
        HeartRateReadoutView(heartRate: nil, isRunning: false)
        
        HeartRateReadoutView(heartRate: 72, isRunning: true)
    }
    .darkSchemePreferred()
}
