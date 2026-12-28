import ScrechKit

struct SpeedTestButton: View {
    @Environment(SpeedTestVM.self) private var vm
    
    @Binding var provider: SpeedTestProvider
    let action: () -> Void
    
    var body: some View {
        HStack {
#if os(visionOS)
            picker
                .buttonStyle(.bordered)
            
            button
                .buttonStyle(.borderedProminent)
#else
            if #available(iOS 26, *) {
                picker
                    .buttonStyle(.glass)
                
                button
                    .buttonStyle(.glassProminent)
            } else {
                picker
                    .buttonStyle(.bordered)
                
                button
                    .buttonStyle(.borderedProminent)
            }
#endif
        }
        .controlSize(.large)
        .frame(maxWidth: 480)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
    }
    
    private var picker: some View {
        SpeedTestProviderPicker(provider: $provider)
            .disabled(vm.isRunning)
    }
    
    private var button: some View {
        Button(action: action) {
            Label(
                vm.isRunning ? "Stop" : "Start",
                systemImage: vm.isRunning ? "stop.fill" : "play.fill"
            )
            .bold()
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity)
            .contentTransition(.symbolEffect(.replace))
        }
        .tint(vm.isRunning ? .red : .blue)
    }
}
