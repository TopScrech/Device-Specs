import ScrechKit

struct HeartRateTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var vm = HeartRateVM()
    
    var body: some View {
        ScrollView {
            VStack {
                HeartRateReadoutView(heartRate: vm.heartRate, isRunning: vm.isRunning)
                
                Text("Wear the watch snugly. The test starts a workout that won't be saved")
                    .footnote()
                    .secondary()
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal)
        }
        .defaultScrollAnchor(.center)
        .navigationTitle("Heart rate")
        .alert("Allow Health access in Settings to run this test", isPresented: $vm.isDenied) {}
        .alert("The heart rate test failed", isPresented: $vm.isFailed) {}
        .onAppear {
            vm.start()
        }
        .onChange(of: scenePhase) {
            switch scenePhase {
            case .active: vm.start()
            case .background: vm.stop()
            default: break
            }
        }
        .onDisappear {
            vm.stop()
        }
    }
}

#Preview {
    NavigationStack {
        HeartRateTestView()
    }
    .darkSchemePreferred()
}
