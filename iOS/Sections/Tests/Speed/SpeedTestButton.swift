import ScrechKit

struct SpeedTestButton: View {
    @Environment(SpeedTestVM.self) private var vm
    
    @Binding var provider: SpeedTestProvider
    let action: () -> Void
    
    var body: some View {
        VStack {
            Picker("Server", selection: $provider) {
                ForEach(SpeedTestProvider.allCases, id: \.self) {
                    Text(verbatim: $0.title)
                }
            }
            .pickerStyle(.segmented)
            .frame(maxWidth: 320)
            .disabled(vm.isRunning)
            
            if #available(iOS 26, *) {
                button
                    .buttonStyle(.glassProminent)
            } else {
                button
                    .buttonStyle(.borderedProminent)
            }
            
            provider.privacyNote
                .caption()
                .secondary()
                .multilineTextAlignment(.center)
            
            if provider == .mLab, let url = URL(string: "https://www.measurementlab.net/privacy/") {
                Link("Privacy Policy", destination: url)
                    .caption()
            }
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
