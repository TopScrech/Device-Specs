#if os(iOS)
import SwiftUI

/// Reports the angle of the hinge, only the iPhone Duo has one
struct IntroHingeModifier: ViewModifier {
    let action: (Angle?) -> Void
    
    func body(content: Content) -> some View {
        if #available(iOS 27.1, *) {
            content.onHingeChange { _, context in
                action(context.hinge?.angle)
            }
        } else {
            content
        }
    }
}

extension View {
    func onHingeAngleChange(perform action: @escaping (Angle?) -> Void) -> some View {
        modifier(IntroHingeModifier(action: action))
    }
}
#endif
