import SwiftUI
import AVFoundation

struct CameraPreviewLayerView: UIViewRepresentable {
    let session: AVCaptureSession
    let device: AVCaptureDevice?
    let onEvent: (CameraPreviewEvent) -> Void
    
    func makeUIView(context: Context) -> CameraPreviewUIView {
        CameraPreviewUIView(session: session)
    }
    
    func updateUIView(_ view: CameraPreviewUIView, context: Context) {
        view.onEvent = onEvent
        view.followRotation(of: device)
    }
}
