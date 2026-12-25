import ScrechKit

struct SpeedTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var vm = SpeedTestVM()
    @State private var isDataAlertPresented = false
    
    var body: some View {
        List {
            Section {
                SpeedTestStatusView(phase: vm.phase, speed: vm.currentSpeed)
            }
            
            Section {
                Button(
                    vm.isRunning ? "Stop" : "Start",
                    systemImage: vm.isRunning ? "stop.fill" : "play.fill",
                    action: toggle
                )
            } footer: {
                Text("The test connects to Cloudflare, which can see your IP address")
            }
            
            SpeedTestResultsView(vm.results)
        }
        .navigationTitle("Network speed")
        .scrollIndicators(.never)
        .sensoryFeedback(.success, trigger: vm.results.upload) { _, upload in
            upload != nil
        }
        .alert("Use cellular data?", isPresented: $isDataAlertPresented) {
            Button("Start") {
                vm.start()
            }
            
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The test can use around 400 MB")
        }
        .alert("The speed test failed", isPresented: $vm.isFailed) {} message: {
            Text("Check your connection or try again later")
        }
        .task {
            await vm.monitorNetwork()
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
    
    private func toggle() {
        if vm.isRunning {
            vm.stop()
        } else if vm.isExpensive {
            isDataAlertPresented = true
        } else {
            vm.start()
        }
    }
}

#Preview {
    NavigationStack {
        SpeedTestView()
    }
    .darkSchemePreferred()
}
