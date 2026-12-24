import FoundationModels

@Generable
@available(iOS 26, *)
struct CameraInfo {
    @Guide(description: "LiDAR capability")
    let hasLidar: Bool
    
    @Guide(description: "Apple Reference Image capture support")
    let supportsAppleReferenceImage: Bool
}
