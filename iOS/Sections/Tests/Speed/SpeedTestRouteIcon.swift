import ScrechKit

struct SpeedTestRouteIcon: View {
    @ScaledMetric private var size = 40.0
    
    private let icon: String
    private let isActive: Bool
    
    init(_ icon: String, isActive: Bool) {
        self.icon = icon
        self.isActive = isActive
    }
    
    var body: some View {
        Image(systemName: icon)
            .headline()
            .foregroundStyle(isActive ? .primary : .tertiary)
            .frame(width: size, height: size)
            .background(.quaternary.opacity(0.5), in: .circle)
            .accessibilityHidden(true)
    }
}
