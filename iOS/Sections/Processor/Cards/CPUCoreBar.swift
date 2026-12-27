import ScrechKit

struct CPUCoreBar: View {
    private let core: Int
    private let usage: Double
    
    init(core: Int, usage: Double) {
        self.core = core
        self.usage = usage
    }
    
    var body: some View {
        Color(.tertiarySystemFill)
            .overlay(alignment: .bottom) {
                Color.blue
                    .scaleEffect(y: usage, anchor: .bottom)
            }
            .frame(minHeight: 96, maxHeight: .infinity)
            .clipShape(.rect(cornerRadius: 6, style: .continuous))
            .animation(.smooth, value: usage)
            .accessibilityElement()
            .accessibilityLabel(Text(verbatim: "\(String(localized: "Core")) \(core)"))
            .accessibilityValue(Text(usage, format: .percent.precision(.fractionLength(0))))
    }
}

#Preview {
    HStack {
        CPUCoreBar(core: 1, usage: 0.05)
        
        CPUCoreBar(core: 2, usage: 0.6)
        
        CPUCoreBar(core: 3, usage: 0.95)
    }
    .padding()
    .darkSchemePreferred()
}
