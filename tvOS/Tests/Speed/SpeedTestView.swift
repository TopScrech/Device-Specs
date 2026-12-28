import SwiftUI

struct SpeedTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @AppStorage("speed_test_provider") private var provider = SpeedTestProvider.cloudflare
    @AppStorage("speed_test_mlab_consent") private var hasMLabConsent = false
    
    @State private var vm = SpeedTestVM(SpeedTestResults(), history: SpeedTestHistory())
    @State private var isDataAlertPresented = false
    @State private var isConsentAlertPresented = false
    
    var body: some View {
        VStack(spacing: HomeCardMetrics.spacing) {
            SpeedTestResultsView(
                vm.results,
                connection: vm.connection,
                provider: vm.results.provider ?? provider,
                phase: vm.phase,
                currentHistory: vm.currentHistory
            )
            
            SpeedTestControls(provider: $provider, action: toggle)
        }
        .navigationTitle("Network speed")
        .environment(vm)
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
    /// There is no browser on tvOS, so the address of the privacy policy is a part of the text
    private var consentMessage: String {
        let consent = String(localized: "M-Lab permanently publishes your test results and IP address as open data. You must be at least 16 to use it")
        let policy = String(localized: "Privacy Policy") + ": measurementlab.net/privacy"
        var parts = [consent, policy]
        
        if vm.isExpensive {
            parts.append(String(localized: "The test can use around 400 MB"))
        }
        
        return parts.joined(separator: "\n\n")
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
