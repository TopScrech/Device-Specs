import FoundationModels

@available(iOS 26, *)
struct GetNetworkInfo: Tool {
    let name = "getNetworkInfo"
    let description = "Gets information about the current network connection and Wi-Fi of this device"
    
    @Generable
    struct Arguments {}
    
    /// SSID, BSSID and IP addresses are left out, since the output may be sent to Private Cloud Compute
    @MainActor
    func call(arguments: Arguments) async throws -> NetworkInfo {
        let vm = ConnectivityVM()
        await vm.fetchCurrentStatus()
        
        let signalStrength = vm.signalStrength
        
        return NetworkInfo(
            connectionType: vm.type.replacing("\n", with: ", "),
            status: vm.pathStatus ?? "Unknown",
            unavailableReason: vm.pathUnsatisfiedReason,
            supportedWiFiVersion: NetworkVM.wifiVersion,
            linkQuality: vm.linkQuality,
            wifiSignalStrength: signalStrength?.formatted(.percent.precision(.fractionLength(0))),
            // Without a readable Wi-Fi network the security type falls back to a misleading "None"
            wifiSecurityType: signalStrength == nil ? nil : vm.securityType,
            supportsIPv4: vm.supportsIPv4,
            supportsIPv6: vm.supportsIPv6,
            lowDataMode: vm.lowDataMode
        )
    }
}
