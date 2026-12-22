#if os(iOS)
import SwiftUI

struct IntroContinueButton: View {
    let action: () -> Void
    
    var body: some View {
        if #available(iOS 26, *) {
            Button(action: action) {
                label
            }
            .buttonStyle(.glassProminent)
        } else {
            Button(action: action) {
                label
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    private var label: some View {
        Text("Get Started")
            .bold()
            .frame(maxWidth: 320)
            .padding(.vertical, 6)
    }
}
#endif
