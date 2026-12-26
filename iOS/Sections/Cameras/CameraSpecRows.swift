import SwiftUI

struct CameraSpecRows: View {
    private let camera: Camera
    
    init(_ camera: Camera) {
        self.camera = camera
    }
    
    var body: some View {
        VStack(spacing: 10) {
            if camera.fieldOfView > 0 {
                CameraSpecRow("Field of view", value: "\(Int(camera.fieldOfView.rounded()))°")
            }
            
            CameraSpecRow("HDR photos", value: camera.photoHDR)
            
            CameraSpecRow("HDR video", value: camera.hdrVideo ?? false.yesOrNo())
            
            CameraSpecRow("Extended dynamic range video", value: camera.supportsExtendedDynamicRangeVideo.yesOrNo())
            
            CameraSpecRow("Color space", value: camera.colorSpace)
            
            CameraSpecRow("Exposure", value: camera.exposure)
            
            CameraSpecRow("ISO", value: camera.iso)
            
            CameraSpecRow("Manufacturer", value: camera.manufacturer)
        }
    }
}
