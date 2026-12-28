import ScrechKit

struct SpeakerTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var vm = SpeakerVM()
    
    var body: some View {
        VStack(spacing: HomeCardMetrics.spacing) {
            SpeakerReadoutView(playback: vm.playback)
            
            // The TV, a receiver or headphones, as Apple TV has no speakers of its own
            if let accessoryName = vm.accessoryName {
                Text(verbatim: accessoryName)
                    .footnote()
                    .secondary()
            }
            
            Picker("Speaker", selection: $vm.output) {
                ForEach(SpeakerOutput.available) {
                    Text($0.title)
                        .tag($0)
                }
            }
            .pickerStyle(.segmented)
            
            Button(
                vm.playback.isPlaying ? "Stop" : "Play",
                systemImage: vm.playback.isPlaying ? "stop.fill" : "play.fill"
            ) {
                vm.toggle()
            }
        }
        .navigationTitle("Speakers")
        .onPlayPauseCommand {
            vm.toggle()
        }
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
