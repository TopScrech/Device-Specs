import SwiftUI

struct HomeCardLink<Label: View, Destination: View>: View {
    private let destination: () -> Destination
    private let label: () -> Label
    
    init(
        @ViewBuilder destination: @escaping () -> Destination,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.destination = destination
        self.label = label
    }
    
    var body: some View {
        NavigationLink {
            destination()
        } label: {
            label()
                .homeCard()
        }
#if os(tvOS)
        .buttonStyle(HomeCardButtonStyle())
#else
        .buttonStyle(.plain)
#endif
    }
}
