import ScrechKit

/// Tile for a sensor that reports a state instead of a number
struct SensorStatusTile: View {
    private let title: LocalizedStringKey
    private let icon: String
    private let value: String
    private let tint: Color?
    
    init(
        _ title: LocalizedStringKey,
        icon: String,
        value: String,
        tint: Color? = nil
    ) {
        self.title = title
        self.icon = icon
        self.value = value
        self.tint = tint
    }
    
    var body: some View {
        SensorTile(title) {
            Image(systemName: icon)
                .title()
                .foregroundStyle(tint.map(AnyShapeStyle.init) ?? AnyShapeStyle(.secondary))
                .contentTransition(.symbolEffect(.replace))
                .accessibilityHidden(true)
            
            Spacer(minLength: 12)
            
            Text(value.isEmpty ? "-" : value)
                .title3(.bold)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
    }
}
