import ScrechKit

struct HeadingRow: View {
    private let title: LocalizedStringKey
    private let heading: Double?
    
    init(_ title: LocalizedStringKey, heading: Double?) {
        self.title = title
        self.heading = heading
    }
    
    var body: some View {
        LabeledContent(title) {
            if let heading {
                HStack {
                    Image(systemName: "arrow.up.circle")
                        .title3(.semibold)
                        .foregroundStyle(heading >= 355 || heading <= 5 ? .green : .primary)
                        .rotationEffect(.degrees(heading))
                        .accessibilityHidden(true)
                    
                    Text(heading.formatted(.number.precision(.fractionLength(1))) + "°")
                }
            } else {
                Text(verbatim: "-")
            }
        }
    }
}

#Preview {
    List {
        HeadingRow("True heading", heading: 40)
        HeadingRow("Magnetic heading", heading: nil)
    }
    .darkSchemePreferred()
}
