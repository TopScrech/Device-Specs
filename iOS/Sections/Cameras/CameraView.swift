import ScrechKit

struct CameraView: View {
    private let camera: Camera
    
    init(_ camera: Camera) {
        self.camera = camera
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(camera.name)
                .headline()
            
            CameraMetrics(camera)
            
            Divider()
            
            CameraSpecRows(camera)
        }
        .homeCard()
    }
}
