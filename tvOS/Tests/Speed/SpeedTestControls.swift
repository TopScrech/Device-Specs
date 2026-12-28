import SwiftUI

struct SpeedTestControls: View {
    @Environment(SpeedTestVM.self) private var vm
    
    @Binding var provider: SpeedTestProvider
    let action: () -> Void
    
    var body: some View {
        HStack {
            Button(action: action) {
                Label(
                    vm.isRunning ? "Stop" : "Start",
                    systemImage: vm.isRunning ? "stop.fill" : "play.fill"
                )
                .frame(maxWidth: .infinity)
            }
            
            SpeedTestProviderPicker(provider: $provider)
                .disabled(vm.isRunning)
            
            NavigationLink {
                SpeedTestHistoryView()
                    .environment(vm.history)
            } label: {
                Label("History", systemImage: "clock.arrow.circlepath")
                    .frame(maxWidth: .infinity)
            }
            // Leaving the screen stops the test
            .disabled(vm.isRunning)
        }
    }
}
