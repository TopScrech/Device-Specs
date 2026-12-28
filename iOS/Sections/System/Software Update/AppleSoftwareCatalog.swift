import Foundation

/// Public releases listed by Apple's software lookup service
nonisolated struct AppleSoftwareCatalog: Decodable {
    let publicAssetSets: AssetSets
    
    enum CodingKeys: String, CodingKey {
        case publicAssetSets = "PublicAssetSets"
    }
    
    struct AssetSets: Decodable {
        /// Includes iPadOS, tvOS and watchOS releases as well
        let iOS: [Asset]
        let visionOS: [Asset]?
    }
    
    struct Asset: Decodable {
        let version: String
        let build: String
        let supportedDevices: [String]
        
        enum CodingKeys: String, CodingKey {
            case version = "ProductVersion"
            case build = "Build"
            case supportedDevices = "SupportedDevices"
        }
    }
    
    func releases(for device: String) -> [SoftwareRelease] {
        (publicAssetSets.iOS + (publicAssetSets.visionOS ?? []))
            .filter { $0.supportedDevices.contains(device) }
            .map { SoftwareRelease(version: $0.version, build: $0.build) }
    }
}
