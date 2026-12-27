import SwiftUI

struct CameraTopBar: View {
    @Environment(CameraTestVM.self) private var vm
    @Environment(\.dismiss) private var dismiss
    
    private var isCameraVisible: Bool {
        vm.phase == .ready && !vm.isPhotoPresented
    }
    
    var body: some View {
        HStack {
            if isCameraVisible, vm.hasFlash {
                CameraFlashMenu()
            } else {
                // Keeps the readings in the center
                Color.clear
                    .frame(width: 44, height: 44)
            }
            
            Spacer()
            
            if isCameraVisible {
                CameraReadingsView()
            }
            
            Spacer()
            
            Button {
                if vm.isPhotoPresented {
                    vm.isPhotoPresented = false
                } else {
                    dismiss()
                }
            } label: {
                Image(systemName: "xmark")
                    .foregroundStyle(.white)
                    .modifier(CameraRoundBackground())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close")
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
}
