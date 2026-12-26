import ScrechKit

/// Reading with its name above, for names that are too long to share a line with the value
struct SensorReading: View {
    private let title: LocalizedStringKey
    private let value: String?
    
    init(_ title: LocalizedStringKey, value: String?) {
        self.title = title
        self.value = value
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .caption()
                .secondary()
            
            Text(value ?? "-")
                .headline()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
}
