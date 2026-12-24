import ScrechKit

struct HomeUsageBar: View {
    private let value: Double
    private let axis: Axis
    
    init(_ value: Double, axis: Axis) {
        self.value = min(max(value, 0), 1)
        self.axis = axis
    }
    
    private var isVertical: Bool {
        axis == .vertical
    }
    
    var body: some View {
        Color(.tertiarySystemFill)
            .overlay(alignment: isVertical ? .bottom : .leading) {
                LinearGradient(
                    colors: isVertical ? [.cyan, .blue] : [.indigo, .blue],
                    startPoint: isVertical ? .top : .leading,
                    endPoint: isVertical ? .bottom : .trailing
                )
                .scaleEffect(
                    x: isVertical ? 1 : value,
                    y: isVertical ? value : 1,
                    anchor: isVertical ? .bottom : .leading
                )
            }
            .clipShape(.rect(cornerRadius: isVertical ? 20 : 4, style: .continuous))
            .frame(height: isVertical ? nil : 8)
            .animation(.smooth, value: value)
            .accessibilityElement()
            .accessibilityValue(Text(value, format: .percent.precision(.fractionLength(0))))
    }
}

#Preview {
    HStack {
        HomeUsageBar(0.5, axis: .vertical)
        
        HomeUsageBar(0.75, axis: .horizontal)
    }
    .frame(height: 200)
    .padding()
    .darkSchemePreferred()
}
