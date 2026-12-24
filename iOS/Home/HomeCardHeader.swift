import ScrechKit

struct HomeCardHeader: View {
    private let title: LocalizedStringKey
    
    init(_ title: LocalizedStringKey) {
        self.title = title
    }
    
    var body: some View {
        Text(title)
            .footnote(.semibold)
            .secondary()
            .lineLimit(1)
    }
}
