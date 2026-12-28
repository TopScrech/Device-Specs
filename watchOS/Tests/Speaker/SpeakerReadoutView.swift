import ScrechKit

/// Spectrum and pitch of the sound, redrawn on every frame of the display
struct SpeakerReadoutView: View {
    let playback: SpeakerPlayback
    
    var body: some View {
        TimelineView(.animation(paused: !playback.isPlaying)) { context in
            VStack {
                SpeakerSpectrumView(
                    isPlaying: playback.isPlaying,
                    progress: playback.progress(at: context.date)
                )
                .frame(maxHeight: .infinity)
                
                Text(
                    playback.frequency(at: context.date),
                    format: .measurement(
                        width: .abbreviated,
                        usage: .asProvided,
                        numberFormatStyle: .number.precision(.fractionLength(0))
                    )
                )
                .monospacedDigit()
                .headline()
            }
        }
    }
}
