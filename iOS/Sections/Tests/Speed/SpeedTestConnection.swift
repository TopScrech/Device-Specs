/// Network that the test runs on
struct SpeedTestConnection: Codable, Equatable {
    let type: SpeedTestConnectionType
    
    /// Name of the Wi-Fi network or the cellular technology, as names of carriers aren't available
    /// Wi-Fi names are missing without the access to location
    let name: String?
}
