import SwiftUI

struct MicPlayButtonBackground: ViewModifier {
    func body(content: Content) -> some View {
#if os(visionOS)
        content
            .background(.regularMaterial, in: .circle)
#else
        if #available(iOS 26, *) {
            content
                .glassEffect(.regular.interactive(), in: .circle)
        } else {
            content
                .background(.regularMaterial, in: .circle)
        }
#endif
    }
}
