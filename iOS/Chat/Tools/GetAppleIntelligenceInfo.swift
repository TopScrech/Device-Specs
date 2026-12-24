import FoundationModels

#if canImport(ImagePlayground)
import ImagePlayground
#endif

@available(iOS 26, *)
struct GetAppleIntelligenceInfo: Tool {
    let name = "getAppleIntelligenceInfo"
    let description = "Gets the availability of Apple Intelligence, Foundation Models, Private Cloud Compute, and Image Playground on this device"
    
    @Generable
    struct Arguments {}
    
    @MainActor
    func call(arguments: Arguments) async throws -> AppleIntelligenceInfo {
        AppleIntelligenceInfo(
            foundationModels: foundationModelsStatus,
            privateCloudCompute: privateCloudComputeStatus,
            isImagePlaygroundAvailable: isImagePlaygroundAvailable
        )
    }
    
    private var foundationModelsStatus: String {
        switch SystemLanguageModel.default.availability {
        case .available: "Available"
        case .unavailable(.deviceNotEligible): "Unavailable, device not eligible"
        case .unavailable(.appleIntelligenceNotEnabled): "Unavailable, Apple Intelligence is turned off"
        case .unavailable(.modelNotReady): "Unavailable, model not ready"
        case .unavailable: "Unavailable"
        }
    }
    
    private var privateCloudComputeStatus: String {
        guard #available(anyAppleOS 27, *) else {
            return "Unavailable, requires OS 27 or later"
        }
        
        return switch PrivateCloudComputeLanguageModel().availability {
        case .available: "Available"
        case .unavailable(.deviceNotEligible): "Unavailable, device not eligible"
        case .unavailable(.systemNotReady): "Unavailable, system not ready"
        case .unavailable: "Unavailable"
        }
    }
    
    @MainActor
    private var isImagePlaygroundAvailable: Bool {
#if canImport(ImagePlayground)
        ImagePlaygroundViewController.isAvailable
#else
        false
#endif
    }
}
