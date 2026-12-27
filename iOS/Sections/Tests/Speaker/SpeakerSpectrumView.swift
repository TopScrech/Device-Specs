import ScrechKit

struct SpeakerSpectrumView: View {
    let isPlaying: Bool
    let progress: Double
    
    var body: some View {
        VStack {
            SpeakerSpectrumCanvas(progress: progress, level: isPlaying ? 1 : 0)
                .animation(.smooth(duration: 0.2), value: isPlaying)
            
            // Every octave takes the same width, so the middle of the scale is the middle of the sweep
            ZStack {
                Text(label(at: 0))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                Text(label(at: 0.5))
                
                Text(label(at: 1))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .footnote()
            .secondary()
        }
        // Pitch rises from left to right in every language
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
    
    private func label(at progress: Double) -> String {
        let frequency = Measurement<UnitFrequency>(
            value: SpeakerSweep.frequency(at: progress * SpeakerSweep.duration),
            unit: .hertz
        )
        
        return (frequency.value < 999 ? frequency : frequency.converted(to: .kilohertz))
            .formatted(
                .measurement(
                    width: .abbreviated,
                    usage: .asProvided,
                    numberFormatStyle: .number.precision(.fractionLength(0))
                )
            )
    }
}

#Preview("Idle") {
    SpeakerSpectrumView(isPlaying: false, progress: 0)
        .padding()
        .darkSchemePreferred()
}

#Preview("Playing") {
    SpeakerSpectrumView(isPlaying: true, progress: 0.6)
        .padding()
        .darkSchemePreferred()
}
