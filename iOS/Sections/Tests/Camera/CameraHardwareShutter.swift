import SwiftUI
import AVKit

/// Takes photos with the volume buttons and Camera Control
struct CameraHardwareShutter: ViewModifier {
    let isEnabled: Bool
    let action: () -> Void
    
    func body(content: Content) -> some View {
        if #available(iOS 18, *) {
            content
                .onCameraCaptureEvent(isEnabled: isEnabled) {
                    if $0.phase == .ended {
                        action()
                    }
                }
        } else {
            content
        }
    }
}
