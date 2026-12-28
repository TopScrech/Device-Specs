import ScrechKit

struct SpeakerTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var vm = SpeakerVM()
    
    var body: some View {
        VStack(spacing: 20) {
            SpeakerReadoutView(playback: vm.playback)
            
            if let accessoryName = vm.accessoryName {
                Text("Disconnect \(accessoryName) to test the built-in speakers")
                    .footnote()
                    .secondary()
                    .multilineTextAlignment(.center)
            }
            
            Picker("Speaker", selection: $vm.output) {
                ForEach(SpeakerOutput.available) {
                    Text($0.title)
                        .tag($0)
                }
            }
            .pickerStyle(.segmented)
            
#if !os(visionOS)
            // The Digital Crown changes the volume of Apple Vision Pro
            VolumeSlider()
                .frame(height: 32)
#endif
            
            SpeakerPlayButton(playback: vm.playback) {
                vm.toggle()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("Speakers")
        .navigationBarTitleDisplayMode(.inline)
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
