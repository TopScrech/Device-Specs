import ScrechKit

struct MicRecordButton: View {
    let isRecording: Bool
    let progress: Double
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .stroke(.quaternary, lineWidth: 5)
                
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(.red, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .opacity(isRecording ? 1 : 0)
                
                RoundedRectangle(cornerRadius: isRecording ? 8 : 32)
                    .fill(.red)
                    .frame(width: isRecording ? 32 : 64, height: isRecording ? 32 : 64)
                    .animation(.snappy, value: isRecording)
            }
            .frame(width: 80, height: 80)
            .contentShape([.interaction, .hoverEffect], .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isRecording ? Text("Stop") : Text("Record"))
    }
}

#Preview {
    HStack {
        MicRecordButton(isRecording: false, progress: 0) {}
        
        MicRecordButton(isRecording: true, progress: 0.4) {}
    }
    .darkSchemePreferred()
}
