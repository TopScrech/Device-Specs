import SwiftUI

struct SpeedTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @AppStorage("speed_test_provider") private var provider = SpeedTestProvider.cloudflare
    
    @State private var vm = SpeedTestVM(SpeedTestResults(), history: SpeedTestHistory())
    @State private var isDataAlertPresented = false
    
    var body: some View {
        List {
            Button(
                vm.isRunning ? "Stop" : "Start",
                systemImage: vm.isRunning ? "stop.fill" : "play.fill",
                action: toggle
            )
            .foregroundStyle(vm.isRunning ? .red : .blue)
            
            SpeedTestResultsSection(
                results: vm.results,
                connection: vm.connection,
                phase: vm.phase,
                currentHistory: vm.currentHistory
            )
            
            Section {
                Picker("Server", selection: $provider) {
                    ForEach(SpeedTestProvider.available, id: \.self) {
                        Text(verbatim: $0.title)
                    }
                }
                
                NavigationLink {
                    SpeedTestHistoryView()
                        .environment(vm.history)
                } label: {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
            }
            // Leaving the screen stops the test
            .disabled(vm.isRunning)
        }
        .navigationTitle("Network speed")
        .sensoryFeedback(.success, trigger: vm.finishedTests)
        .alert("Use cellular data?", isPresented: $isDataAlertPresented) {
            Button("Start") {
                vm.start(with: provider)
            }
            
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The test can use around 400 MB")
        }
        .alert(vm.failure.title, isPresented: $vm.isFailed) {} message: {
            vm.failure.message
        }
        .onAppear {
            vm.history.load()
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
            vm.start(with: provider)
        }
    }
}

#Preview {
    NavigationStack {
        SpeedTestView()
    }
    .darkSchemePreferred()
}
