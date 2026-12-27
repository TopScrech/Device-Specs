import SwiftUI

struct CameraControlsView: View {
    @Environment(CameraTestVM.self) private var vm
    
    let isLandscape: Bool
    
    var body: some View {
        let layout = isLandscape ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        
        layout {
            CameraThumbnailButton()
            
            Spacer()
            
            CameraShutterButton {
                Task {
                    await vm.capture()
                }
            }
            .disabled(!vm.canCapture)
            
            Spacer()
            
            CameraSwitchButton()
        }
        .frame(maxWidth: isLandscape ? nil : 420, maxHeight: isLandscape ? 420 : nil)
        .padding(24)
    }
}
