import ScrechKit

struct MemoryUsageBar: View {
    private let value: Double
    private let tint: Gradient
    
    init(_ value: Double, tint: Gradient) {
        self.value = min(max(value, 0), 1)
        self.tint = tint
    }
    
    var body: some View {
        Color(.tertiarySystemFill)
            .overlay(alignment: .leading) {
                LinearGradient(gradient: tint, startPoint: .leading, endPoint: .trailing)
                    .scaleEffect(x: value, anchor: .leading)
            }
            .clipShape(.rect(cornerRadius: 10, style: .continuous))
            .frame(height: 36)
            .animation(.smooth, value: value)
            // The rows below read the same values
            .accessibilityHidden(true)
    }
}
