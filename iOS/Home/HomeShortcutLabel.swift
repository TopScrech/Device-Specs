import ScrechKit

struct HomeShortcutLabel: View {
    private let title: LocalizedStringKey
    private let icon: String
    
    init(_ title: LocalizedStringKey, icon: String) {
        self.title = title
        self.icon = icon
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Image(systemName: icon)
                .title()
                .secondary()
                .accessibilityHidden(true)
            
            Spacer(minLength: 16)
            
            Text(title)
                .title2(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
    }
}
