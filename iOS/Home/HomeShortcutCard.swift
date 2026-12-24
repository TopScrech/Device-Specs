import SwiftUI

/// Card that opens a screen registered in `NavDestinations`
struct HomeShortcutCard: View {
    @Environment(NavState.self) private var nav
    
    private let title: LocalizedStringKey
    private let icon: String
    private let destination: NavDestinations
    
    init(_ title: LocalizedStringKey, icon: String, destination: NavDestinations) {
        self.title = title
        self.icon = icon
        self.destination = destination
    }
    
    var body: some View {
        Button {
            nav.navigate(destination)
        } label: {
            HomeShortcutLabel(title, icon: icon)
                .homeCard()
        }
        .buttonStyle(.plain)
    }
}
