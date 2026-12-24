import SwiftUI

struct AppleIntelligenceSupportRow: View {
    let isSupported: Bool
    
    var body: some View {
        LabeledContent {
            Text(isSupported ? "Supported" : "Unsupported")
        } label: {
            Label {
                Text("Image Playground")
            } icon: {
                Image(.imagePlayground)
                    .resizable()
                    .frame(32)
            }
        }
        .padding(.vertical, 5)
    }
}
