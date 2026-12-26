import SwiftUI

/// Tile with the name of a sensor at the top and its readings at the bottom
struct SensorTile<Content: View>: View {
    private let title: LocalizedStringKey
    private let content: Content
    
    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            HomeCardHeader(title)
            
            Spacer(minLength: 12)
            
            content
        }
        .homeCard()
        .accessibilityElement(children: .combine)
    }
}
