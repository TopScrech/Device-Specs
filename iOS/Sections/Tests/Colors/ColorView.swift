import SwiftUI

struct ColorView: View {
#if os(iOS)
    @Environment(NavState.self) private var nav: NavState?
    @State private var id = UUID()
#endif
    
    private let color: Color
    
    init(_ color: Color) {
        self.color = color
    }
    
    var body: some View {
        color
            .ignoresSafeArea()
#if os(iOS)
            .onAppear {
                nav?.hideStatusBar(for: id)
            }
            .onDisappear {
                nav?.showStatusBar(for: id)
            }
#endif
    }
}

#Preview {
    ColorView(.red)
        .darkSchemePreferred()
}
