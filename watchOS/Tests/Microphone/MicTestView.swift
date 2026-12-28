import ScrechKit

struct MicTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var vm = MicVM()
    
    var body: some View {
        VStack {
            MicWaveView(level: vm.level)
                .frame(maxHeight: .infinity)
                .padding(.horizontal, -8)
            
            Text(
                Duration.seconds(vm.displayedTime),
                format: .units(allowed: [.seconds], width: .narrow, fractionalPart: .show(length: 1))
            )
            .monospacedDigit()
            .headline()
            
            HStack {
                Button(
                    vm.state == .recording ? "Stop" : "Record",
                    systemImage: vm.state == .recording ? "stop.fill" : "mic.fill"
                ) {
                    vm.toggleRecording()
                }
                .tint(.red)
                
                Button(
                    vm.state == .playing ? "Stop" : "Play",
                    systemImage: vm.state == .playing ? "stop.fill" : "play.fill"
                ) {
                    vm.togglePlayback()
                }
                .disabled(!vm.canPlay)
            }
            .labelStyle(.iconOnly)
        }
        .padding(.horizontal)
        .navigationTitle("Microphone")
        .alert("Microphone access is denied", isPresented: $vm.isPermissionDenied) {} message: {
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
