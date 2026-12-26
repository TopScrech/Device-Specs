import SwiftUI

/// The numbers people compare cameras by
struct CameraMetrics: View {
    private let camera: Camera
    
    init(_ camera: Camera) {
        self.camera = camera
    }
    
    var body: some View {
        HStack(alignment: .top) {
            if let megapixels = camera.megapixels {
                CameraMetric("Resolution", value: "\(megapixels) \(String(localized: "MP"))")
            }
            
            if let focalLength = camera.focalLength {
                CameraMetric("Focal length", value: "\(focalLength) mm")
            }
            
            if camera.lensAperture > 0 {
                CameraMetric("Aperture", value: "ƒ/" + camera.lensAperture.formatted(.number.precision(.fractionLength(0...2))))
            }
        }
    }
}
