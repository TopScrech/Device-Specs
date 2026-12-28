import ScrechKit

/// Wide card with a title, a value and its detail on the left and a symbol on the right
struct HomeSummaryCard<Destination: View>: View {
    private let title: LocalizedStringKey
    private let value: String
    private let detail: Text
    private let icon: String
    private let destination: () -> Destination
    
    init(
        _ title: LocalizedStringKey,
        value: String,
        detail: Text,
        icon: String,
        @ViewBuilder destination: @escaping () -> Destination
    ) {
        self.title = title
        self.value = value
        self.detail = detail
        self.icon = icon
        self.destination = destination
    }
    
    var body: some View {
        HomeCardLink {
            destination()
        } label: {
            HStack {
                VStack(alignment: .leading) {
                    HomeCardHeader(title)
                    
                    Spacer(minLength: 16)
                    
                    Text(value)
                        .title(.bold)
                        .minimumScaleFactor(0.5)
                    
                    detail
                        .footnote()
                        .secondary()
                }
                .lineLimit(1)
                
                Spacer()
                
                Image(systemName: icon)
                    .largeTitle()
                    .secondary()
                    .accessibilityHidden(true)
            }
        }
    }
}
