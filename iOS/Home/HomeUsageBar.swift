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
    
    private var thickness: Double {
#if os(tvOS)
        16
#else
        8
#endif
    }
    
    private var track: Color {
#if os(tvOS)
        .primary.opacity(0.12)
#else
        Color(.tertiarySystemFill)
#endif
    }
    
    var body: some View {
        track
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
            .clipShape(.rect(cornerRadius: isVertical ? 20 : thickness / 2, style: .continuous))
            .frame(height: isVertical ? nil : thickness)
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
