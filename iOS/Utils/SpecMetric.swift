import ScrechKit

struct SpecMetric: View {
    private let title: LocalizedStringKey
    private let value: String
    
    init(_ title: LocalizedStringKey, value: String) {
        self.title = title
        self.value = value
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value.isEmpty ? "-" : value)
                .title2(.bold)
            
            Text(title)
                .caption()
                .secondary()
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
