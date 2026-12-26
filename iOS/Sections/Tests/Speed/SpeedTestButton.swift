import ScrechKit

struct SpeedTestButton: View {
    @Environment(SpeedTestVM.self) private var vm
    
    let action: () -> Void
    
    var body: some View {
        VStack {
            if #available(iOS 26, *) {
                button
                    .buttonStyle(.glassProminent)
            } else {
                button
                    .buttonStyle(.borderedProminent)
            }
            
            Text("The test connects to Cloudflare, which can see your IP address")
                .caption()
                .secondary()
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
    }
    
    private var button: some View {
        Button(action: action) {
            Label(
                vm.isRunning ? "Stop" : "Start",
                systemImage: vm.isRunning ? "stop.fill" : "play.fill"
            )
            .bold()
            .frame(maxWidth: 320)
            .contentTransition(.symbolEffect(.replace))
        }
        .controlSize(.large)
        .tint(vm.isRunning ? .red : .blue)
    }
}
