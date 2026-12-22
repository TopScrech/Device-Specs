import SwiftUI

struct VisionIntroContinueButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text("Get Started")
                .bold()
                .frame(minWidth: 240)
        }
        .buttonStyle(.borderedProminent)
        .tint(.blue)
        .controlSize(.large)
    }
}
