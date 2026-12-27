import SwiftUI

/// Opens the last photo
struct CameraThumbnailButton: View {
    @Environment(CameraTestVM.self) private var vm
    
    var body: some View {
        Button {
            vm.isPhotoPresented = true
        } label: {
            ZStack {
                if let photo = vm.photo {
                    Image(decorative: photo.image, scale: 1)
                        .resizable()
                        .scaledToFill()
                }
            }
            .modifier(CameraRoundBackground(size: 52))
            .clipShape(.circle)
        }
        .buttonStyle(.plain)
        .disabled(vm.photo == nil)
        .accessibilityLabel("Photo")
    }
}
