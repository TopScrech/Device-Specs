import ScrechKit

struct MicPlayButton: View {
    let isPlaying: Bool
    let progress: Double
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                // Same sizes as in the record button
                Circle()
                    .stroke(.quaternary, lineWidth: 5)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(.tint, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .opacity(isPlaying ? 1 : 0)
                
                Image(systemName: isPlaying ? "stop.fill" : "play.fill")
                    .title()
                    .foregroundStyle(.primary)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 64, height: 64)
                    .modifier(MicPlayButtonBackground())
            }
            .frame(width: 80, height: 80)
            .contentShape([.interaction, .hoverEffect], .circle)
            .animation(.snappy, value: isPlaying)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isPlaying ? Text("Stop") : Text("Play"))
    }
}

#Preview {
    HStack {
        MicPlayButton(isPlaying: false, progress: 0) {}
        
        MicPlayButton(isPlaying: true, progress: 0.4) {}
    }
    .darkSchemePreferred()
}
