import SwiftUI

/// Only the inner circle shrinks when pressed
struct CameraShutterButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Circle()
            .fill(.white)
            .frame(width: 62, height: 62)
            .scaleEffect(configuration.isPressed ? 0.88 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
            .padding(6)
            .overlay {
                Circle()
                    .strokeBorder(.white, lineWidth: 4)
            }
            .contentShape(.circle)
            .accessibilityLabel("Take photo")
    }
}
