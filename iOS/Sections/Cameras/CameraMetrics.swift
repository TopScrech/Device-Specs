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
                SpecMetric("Resolution", value: "\(megapixels) \(String(localized: "MP"))")
            }
            
            if let focalLength = camera.focalLength {
                SpecMetric("Focal length", value: "\(focalLength) mm")
            }
            
            if camera.lensAperture > 0 {
                SpecMetric("Aperture", value: "ƒ/" + camera.lensAperture.formatted(.number.precision(.fractionLength(0...2))))
            }
        }
    }
}
