import ScrechKit

/// Reading with its name on the leading side, for short names such as axes
struct SensorAxisRow: View {
    private let title: LocalizedStringKey
    private let value: String
    
    init(_ title: LocalizedStringKey, value: String) {
        self.title = title
        self.value = value
    }
    
    var body: some View {
        HStack {
            Text(title)
                .secondary()
            
            Spacer(minLength: 4)
            
            Text(value)
                .semibold()
                .layoutPriority(1)
        }
        .subheadline()
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
}
