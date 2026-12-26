extension Camera {
    static let mocks = [
        mock("Back Ultra Wide Camera", aperture: 2.2, focalLength: 13, fieldOfView: 108),
        mock("Back Camera", aperture: 1.78, focalLength: 24, fieldOfView: 74),
        mock("Back Telephoto Camera", aperture: 2.8, focalLength: 100, fieldOfView: 20),
        mock("Front Camera", position: .front, aperture: 1.9, focalLength: 20, fieldOfView: 80)
    ]
    
    private static func mock(
        _ name: String,
        position: CameraPosition = .back,
        aperture: Float,
        focalLength: Int? = nil,
        fieldOfView: Double
    ) -> Camera {
        Camera(
            name: name,
            position: position,
            lensAperture: aperture,
            megapixels: 48,
            focalLength: focalLength,
            fieldOfView: fieldOfView,
            exposure: "Continuous Auto",
            colorSpace: "sRGB",
            iso: "50",
            manufacturer: "Apple Inc.",
            photoHDR: "Smart HDR 5",
            hdrVideo: "3840 x 2160 (120 fps)",
            supportsExtendedDynamicRangeVideo: false
        )
    }
}
