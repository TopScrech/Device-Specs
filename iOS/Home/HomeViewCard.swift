import ScrechKit

struct HomeViewCard<Destination: View>: View {
    private let title: LocalizedStringKey
    private let value: String
    private let suffix: LocalizedStringKey?
    private let detail: Text
    private let destination: () -> Destination
    
    init(
        _ title: LocalizedStringKey,
        value: String,
        suffix: LocalizedStringKey? = nil,
        detail: Text,
        @ViewBuilder destination: @escaping () -> Destination
    ) {
        self.title = title
        self.value = value
        self.suffix = suffix
        self.detail = detail
        self.destination = destination
    }
    
    var body: some View {
        HomeCardLink {
            destination()
        } label: {
            VStack(alignment: .leading) {
                HomeCardHeader(title)
                
                Spacer(minLength: 16)
                
                VStack(alignment: .leading, spacing: 2) {
                    HomeValueText(value, suffix: suffix)
                    
                    detail
                        .footnote()
                        .secondary()
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
    }
}
