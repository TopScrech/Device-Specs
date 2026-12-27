import SwiftUI

struct CameraSpecRows: View {
    private let camera: Camera
    
    init(_ camera: Camera) {
        self.camera = camera
    }
    
    var body: some View {
        VStack(spacing: 10) {
            if camera.fieldOfView > 0 {
                SpecRow("Field of view", value: "\(Int(camera.fieldOfView.rounded()))°")
            }
            
            SpecRow("HDR photos", value: camera.photoHDR)
            
            SpecRow("HDR video", value: camera.hdrVideo ?? false.yesOrNo())
            
            SpecRow("Extended dynamic range video", value: camera.supportsExtendedDynamicRangeVideo.yesOrNo())
            
            SpecRow("Color space", value: camera.colorSpace)
            
            SpecRow("Exposure", value: camera.exposure)
            
            SpecRow("ISO", value: camera.iso)
            
            SpecRow("Manufacturer", value: camera.manufacturer)
        }
    }
}
