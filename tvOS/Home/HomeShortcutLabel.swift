import ScrechKit

/// One line, so that the whole Home screen fits on the TV
struct HomeShortcutLabel: View {
    private let title: LocalizedStringKey
    private let icon: String
    
    init(_ title: LocalizedStringKey, icon: String) {
        self.title = title
        self.icon = icon
    }
    
    var body: some View {
        HStack {
            Text(title)
                .title3(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            
            Spacer()
            
            Image(systemName: icon)
                .title3()
                .secondary()
                .accessibilityHidden(true)
        }
    }
}
