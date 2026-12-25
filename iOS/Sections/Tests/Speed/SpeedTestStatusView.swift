import ScrechKit

struct SpeedTestStatusView: View {
    let phase: SpeedTestPhase
    let speed: Double
    
    private var title: LocalizedStringKey {
        switch phase {
        case .idle: "Ready"
        case .latency: "Latency"
        case .download: "Download"
        case .upload: "Upload"
        }
    }
    
    private var isTransferring: Bool {
        phase == .download || phase == .upload
    }
    
    var body: some View {
        VStack {
            SpeedTestValueView(isTransferring ? speed : nil, unit: "Mbps")
                .largeTitle(.bold)
                .contentTransition(.numericText(value: speed))
                .animation(.default, value: speed)
            
            Text(title)
                .secondary()
        }
        .frame(maxWidth: .infinity)
        .padding()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        SpeedTestStatusView(phase: .idle, speed: 0)
        
        SpeedTestStatusView(phase: .download, speed: 427.9)
    }
    .darkSchemePreferred()
}
