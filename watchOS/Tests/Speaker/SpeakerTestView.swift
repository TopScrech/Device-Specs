import ScrechKit

struct SpeakerTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var vm = SpeakerVM()
    
    var body: some View {
        VStack {
            SpeakerReadoutView(playback: vm.playback)
            
            if let accessoryName = vm.accessoryName {
                Text("Disconnect \(accessoryName) to test the built-in speakers")
                    .caption2()
                    .secondary()
                    .multilineTextAlignment(.center)
            }
            
            HStack {
                VolumeControl()
                    .fixedSize()
                
                Button(
                    vm.playback.isPlaying ? "Stop" : "Play",
                    systemImage: vm.playback.isPlaying ? "stop.fill" : "play.fill"
                ) {
                    vm.toggle()
                }
                .labelStyle(.iconOnly)
            }
        }
        .padding(.horizontal)
        .navigationTitle("Speakers")
        .alert("The speaker test failed", isPresented: $vm.isFailed) {}
        .task {
            await vm.observeRouteChanges()
        }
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
        SpeakerTestView()
    }
    .darkSchemePreferred()
}
