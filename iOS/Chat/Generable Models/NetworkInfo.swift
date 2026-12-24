import FoundationModels

@Generable
@available(iOS 26, *)
struct NetworkInfo {
    @Guide(description: "Current connection types, such as Wi-Fi or Cellular")
    let connectionType: String
    
    @Guide(description: "Connection status")
    let status: String
    
    @Guide(description: "Reason the connection is unavailable, or nil when connected")
    let unavailableReason: String?
    
    @Guide(description: "Newest Wi-Fi version supported by the device")
    let supportedWiFiVersion: String
    
    @Guide(description: "Connection link quality, or nil when unavailable")
    let linkQuality: String?
    
    @Guide(description: "Wi-Fi signal strength percentage, or nil when Wi-Fi details are unavailable")
    let wifiSignalStrength: String?
    
    @Guide(description: "Wi-Fi security type, or nil when Wi-Fi details are unavailable")
    let wifiSecurityType: String?
    
    @Guide(description: "IPv4 support of the current connection")
    let supportsIPv4: Bool
    
    @Guide(description: "IPv6 support of the current connection")
    let supportsIPv6: Bool
    
    @Guide(description: "Is Low Data Mode enabled for the current connection")
    let lowDataMode: Bool
}
