#if os(iOS)
import ScrechKit

struct IntroFooterView: View {
    let isFinished: Bool
    let action: () -> Void
    
    var body: some View {
        ZStack {
            if isFinished {
                IntroContinueButton(action: action)
                    .transition(.blurReplace)
            }
        }
        // Reserves space for the button, so the phone stays in place when it appears
        .frame(minHeight: 50)
        .animation(.smooth(duration: 0.5), value: isFinished)
    }
}
#endif
