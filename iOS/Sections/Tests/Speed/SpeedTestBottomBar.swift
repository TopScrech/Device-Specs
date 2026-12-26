import SwiftUI

/// Keeps the content readable while it scrolls under the bar
struct SpeedTestBottomBar<Bar: View>: ViewModifier {
    @ViewBuilder let bar: Bar
    
    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .safeAreaBar(edge: .bottom) {
                    bar
                }
        } else {
            content
                .safeAreaInset(edge: .bottom) {
                    bar
                        .background(.bar)
                }
        }
    }
}
