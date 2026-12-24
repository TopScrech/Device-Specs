import SwiftUI

struct HomeCameraCard: View {
    @Environment(CameraVM.self) private var camera
    
    private var megapixels: String {
        CameraVM.mainCameraMegapixels.map(String.init) ?? ""
    }
    
    var body: some View {
        HomeViewCard("Camera", value: megapixels, suffix: "MP", detail: Text("Main camera")) {
            CameraSpecs()
                .environment(camera)
        }
    }
}
