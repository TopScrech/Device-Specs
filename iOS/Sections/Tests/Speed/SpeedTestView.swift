import ScrechKit

struct SpeedTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    
    @AppStorage("speed_test_provider") private var provider = SpeedTestProvider.cloudflare
    @AppStorage("speed_test_mlab_consent") private var hasMLabConsent = false
    
    @State private var vm: SpeedTestVM
    @State private var isDataAlertPresented = false
    @State private var isConsentAlertPresented = false
    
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
            provider: vm.results.provider ?? provider,
            phase: vm.phase,
            currentHistory: vm.currentHistory
        )
        .modifier(SpeedTestBottomBar {
            SpeedTestButton(provider: $provider, action: toggle)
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
                vm.start(with: provider)
            }
            
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The test can use around 400 MB")
        }
        .alert("Publish your test results?", isPresented: $isConsentAlertPresented) {
            Button("Agree") {
                hasMLabConsent = true
                vm.start(with: provider)
            }
            
            if let url = URL(string: "https://www.measurementlab.net/privacy/") {
                Button("Privacy Policy") {
                    openURL(url)
                }
            }
            
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(verbatim: consentMessage)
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
#if os(iOS)
        .task {
            await vm.monitorCellular()
        }
#endif
        .onChange(of: scenePhase) {
            if scenePhase == .background {
                vm.stop()
            }
        }
        .onDisappear {
            vm.stop()
        }
    }
    
    /// Also warns about the cellular data, as only one alert is shown
    private var consentMessage: String {
        let consent = String(localized: "M-Lab permanently publishes your test results and IP address as open data. You must be at least 16 to use it")
        
        guard vm.isExpensive else {
            return consent
        }
        
        return consent + "\n\n" + String(localized: "The test can use around 400 MB")
    }
    
    private func toggle() {
        if vm.isRunning {
            vm.stop()
        } else if provider == .mLab, !hasMLabConsent {
            isConsentAlertPresented = true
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

#Preview("Results") {
    NavigationStack {
        SpeedTestView(mock: .mock)
    }
    .darkSchemePreferred()
}
