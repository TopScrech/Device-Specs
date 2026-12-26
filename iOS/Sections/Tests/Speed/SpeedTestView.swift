import ScrechKit

struct SpeedTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var vm: SpeedTestVM
    @State private var isDataAlertPresented = false
    
    init() {
        _vm = State(initialValue: SpeedTestVM(SpeedTestResults(), history: SpeedTestHistory()))
    }
    
    /// Shows a finished test with a history that isn't saved
    init(mock results: SpeedTestResults) {
        _vm = State(initialValue: SpeedTestVM(results, history: .mock))
    }
    
    var body: some View {
        SpeedTestResultsView(
            vm.results,
            connection: vm.connection,
            phase: vm.phase,
            currentHistory: vm.currentHistory
        )
        .modifier(SpeedTestBottomBar {
            SpeedTestButton(action: toggle)
        })
        .navigationTitle("Network speed")
        .toolbar {
            NavigationLink {
                SpeedTestHistoryView()
                    .environment(vm.history)
            } label: {
                Label("History", systemImage: "clock.arrow.circlepath")
            }
            // Leaving the screen stops the test
            .disabled(vm.isRunning)
        }
        .environment(vm)
        .sensoryFeedback(.success, trigger: vm.finishedTests)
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
        .onAppear {
            vm.history.load()
        }
        .task {
            await vm.monitorNetwork()
        }
        .task {
            await vm.monitorCellular()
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

#Preview("Results") {
    NavigationStack {
        SpeedTestView(mock: .mock)
    }
    .darkSchemePreferred()
}
