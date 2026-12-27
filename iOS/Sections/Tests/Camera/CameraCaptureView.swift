import SwiftUI

struct CameraCaptureView: View {
    @Environment(CameraTestVM.self) private var vm
    
    @State private var isLandscape = false
    
    var body: some View {
        // Preserves the preview when the device is rotated
        let layout = isLandscape ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
        
        layout {
            CameraPreviewView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            CameraControlsView(isLandscape: isLandscape)
        }
        .onGeometryChange(for: Bool.self) {
            $0.size.width > $0.size.height
        } action: {
            isLandscape = $0
        }
        .modifier(CameraHardwareShutter(isEnabled: vm.canCapture && !vm.isPhotoPresented) {
            Task {
                await vm.capture()
            }
        })
    }
}
