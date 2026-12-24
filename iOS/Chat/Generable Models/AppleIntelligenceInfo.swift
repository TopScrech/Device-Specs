import FoundationModels

@Generable
@available(iOS 26, *)
struct AppleIntelligenceInfo {
    @Guide(description: "Apple Intelligence and on-device Foundation Models availability, with the reason when unavailable")
    let foundationModels: String
    
    @Guide(description: "Private Cloud Compute availability, with the reason when unavailable")
    let privateCloudCompute: String
    
    @Guide(description: "Image Playground availability")
    let isImagePlaygroundAvailable: Bool
}
