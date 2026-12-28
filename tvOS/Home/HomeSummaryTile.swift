import ScrechKit

/// Wide tile with a value and its detail
struct HomeSummaryTile: View {
    private let title: LocalizedStringKey
    private let value: String
    private let detail: Text
    private let isNameHidden: Bool
    
    init(_ title: LocalizedStringKey, value: String, detail: Text, isNameHidden: Bool) {
        self.title = title
        self.value = value
        self.detail = detail
        self.isNameHidden = isNameHidden
    }
    
    var body: some View {
        HomeExpandingTile(title, isNameHidden: isNameHidden) {
            VStack(alignment: .leading) {
                Text(value)
                    .title(.bold)
                    .minimumScaleFactor(0.5)
                
                detail
                    .footnote()
                    .secondary()
            }
            .lineLimit(1)
        } picture: {
            EmptyView()
        }
    }
}
