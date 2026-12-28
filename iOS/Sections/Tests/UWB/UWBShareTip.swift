import SwiftUI
import TipKit

/// Explains that the test needs a second device
struct UWBShareTip: Tip {
    var title: Text {
        Text("Open this test on another iPhone or your Apple Watch")
    }
    
    var image: Image? {
        Image(systemName: "iphone.radiowaves.left.and.right")
    }
}

#Preview {
    TipView(UWBShareTip())
        .tipViewStyle(UWBShareTipViewStyle())
        .padding()
        .task {
            try? Tips.configure()
        }
}
