import ScrechKit

struct MicWaveView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    let level: Double
    
    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            MicWaveCanvas(
                time: reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate,
                level: level
            )
            .animation(.smooth(duration: 0.2), value: level)
        }
        .accessibilityHidden(true)
    }
}

#Preview("Silence") {
    MicWaveView(level: 0)
        .darkSchemePreferred()
}

#Preview("Speech") {
    MicWaveView(level: 0.6)
        .darkSchemePreferred()
}
