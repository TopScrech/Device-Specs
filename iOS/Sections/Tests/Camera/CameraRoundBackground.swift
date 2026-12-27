import SwiftUI

/// Shape shared by the buttons around the preview
struct CameraRoundBackground: ViewModifier {
    var size = 44.0
    
    func body(content: Content) -> some View {
        content
            .frame(width: size, height: size)
            .background(.white.opacity(0.15), in: .circle)
            .contentShape(.circle)
    }
}
