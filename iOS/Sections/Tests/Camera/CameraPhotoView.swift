import ScrechKit

struct CameraPhotoView: View {
    @GestureState private var zoom = 1.0
    @GestureState private var zoomAnchor = UnitPoint.center
    
    let photo: CapturedPhoto
    
    var body: some View {
        VStack(spacing: 20) {
            Image(photo.image, scale: 1, label: Text("Photo"))
                .resizable()
                .scaledToFit()
                .scaleEffect(zoom, anchor: zoomAnchor)
                .gesture(
                    MagnifyGesture()
                        .updating($zoom) { value, state, _ in
                            state = max(value.magnification, 1)
                        }
                        .updating($zoomAnchor) { value, state, _ in
                            state = value.startAnchor
                        }
                )
                .animation(.snappy, value: zoom == 1)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                // Zoomed photo goes over the values below
                .zIndex(1)
            
            HStack(alignment: .top) {
                SpecMetric("Resolution", value: "\(photo.megapixels) \(String(localized: "MP"))")
                
                SpecMetric("ISO", value: photo.readings.isoLabel)
                
                SpecMetric("Shutter speed", value: photo.readings.exposureLabel)
            }
            .padding(.horizontal)
        }
        .padding(.bottom)
    }
}
