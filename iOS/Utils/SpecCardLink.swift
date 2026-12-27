import ScrechKit

/// Row at the bottom of a card that opens more details
struct SpecCardLink<Destination: View>: View {
    private let title: LocalizedStringKey
    private let destination: () -> Destination
    
    init(_ title: LocalizedStringKey, @ViewBuilder destination: @escaping () -> Destination) {
        self.title = title
        self.destination = destination
    }
    
    var body: some View {
        NavigationLink {
            destination()
        } label: {
            HStack {
                Text(title)
                
                Spacer()
                
                Image(systemName: "chevron.forward")
                    .footnote(.semibold)
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .subheadline()
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        // The tap area reaches into the spacing around the row
        .padding(.vertical, -12)
    }
}
