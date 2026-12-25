import ScrechKit

struct MicTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var vm = MicVM()
    
    var body: some View {
        VStack(spacing: 20) {
            MicWaveView(level: vm.level)
                .frame(maxHeight: 320)
                .frame(maxHeight: .infinity)
                .padding(.horizontal, -16)
            
            Text(
                Duration.seconds(vm.displayedTime),
                format: .units(allowed: [.seconds], width: .narrow, fractionalPart: .show(length: 1))
            )
            .monospacedDigit()
            .title(.bold)
            
            HStack(spacing: 24) {
                // Keeps the record button in the center
                Color.clear
                    .frame(width: 80, height: 80)
                
                MicRecordButton(isRecording: vm.state == .recording, progress: vm.recordingProgress) {
                    vm.toggleRecording()
                }
                
                MicPlayButton(isPlaying: vm.state == .playing, progress: vm.playbackProgress) {
                    vm.togglePlayback()
                }
                .scaleEffect(vm.canPlay ? 1 : 0.5)
                .opacity(vm.canPlay ? 1 : 0)
                .disabled(!vm.canPlay)
                .accessibilityHidden(!vm.canPlay)
                .animation(.bouncy, value: vm.canPlay)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Microphone")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Microphone access is denied", isPresented: $vm.isPermissionDenied) {
            Button("Go to Settings") {
                openSettings()
            }
            
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Allow microphone access in Settings to run this test")
        }
        .alert("The microphone test failed", isPresented: $vm.isFailed) {}
        .onChange(of: scenePhase) {
            if scenePhase == .background {
                vm.stop()
            }
        }
        .onDisappear {
            vm.stop()
        }
    }
}

#Preview {
    NavigationStack {
        MicTestView()
    }
    .darkSchemePreferred()
}
