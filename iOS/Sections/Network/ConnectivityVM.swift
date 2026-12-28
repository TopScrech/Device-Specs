import Foundation
import Network

#if !os(tvOS)
import NetworkExtension
#endif

@Observable
final class ConnectivityVM {
    @ObservationIgnored private var networkMonitorTask: Task<Void, Never>?

    private var liveType: String = ""
    private var liveSsid: String? = nil
    
    var type: String {
        ValueStore.debugValue(liveType, override: "Wi-Fi")
    }

    var ssid: String? {
        ValueStore.debugValue(liveSsid, override: "Home Wi-Fi")
    }

    private(set) var bssid: String? = nil
    private(set) var signalStrength: Double? // for Wi-Fi
    private(set) var isSecure: Bool?
    private(set) var didAutoJoin: Bool?
    private(set) var didJustJoin: Bool?
    private(set) var isChosenHelper: Bool? // Indicates whether the calling Hotspot Helper is the chosen helper for this network
    private(set) var securityType: String? // for Wi-Fi
    private(set) var pathStatus: String?
    private(set) var pathUnsatisfiedReason: String?
    private(set) var supportsIPv4 = false
    private(set) var supportsIPv6 = false
    private(set) var supportsDNS = false
    private(set) var lowDataMode = false
    private(set) var isExpensive = false // Cellular or Personal Hotspot
    private(set) var isVPNDetected = false
    private(set) var dnsServers: [String] = []
    private(set) var linkQuality: String?
    
    init() {
        monitorNetworkStatus()
    }
    
    private func monitorNetworkStatus() {
        networkMonitorTask = Task { @MainActor [weak self] in
            for await path in NWPathMonitor() {
                await self?.updateNetworkStatus(path)
            }
        }
    }
    
    /// Returns once the first network path is processed
    func fetchCurrentStatus() async {
        for await path in NWPathMonitor() {
            await updateNetworkStatus(path)
            return
        }
    }
    
    private func updateNetworkStatus(_ path: NWPath) async {
#if !os(tvOS)
        await getWiFiInfo()
#endif
        
        liveType = networkActiveInterfacesText(path)
        pathStatus = networkStatusText(path.status)
        pathUnsatisfiedReason = path.status == .unsatisfied ? networkUnsatisfiedReasonText(path.unsatisfiedReason) : nil
        supportsIPv4 = path.supportsIPv4
        supportsIPv6 = path.supportsIPv6
        supportsDNS = path.supportsDNS
        lowDataMode = path.isConstrained
        isExpensive = path.isExpensive
        isVPNDetected = usesTunnel(path)
        dnsServers = path.status == .satisfied ? DNSServers.fetch() : []
        
        if #available(anyAppleOS 26, *) {
            linkQuality = networkLinkQualityText(path.linkQuality)
        } else {
            linkQuality = nil
        }
    }
    
    /// There is no public API to detect a VPN of another app, so this looks for a tunnel on the current path
    /// System tunnels are not listed there, and neither are VPNs that route only some of the traffic
    private func usesTunnel(_ path: NWPath) -> Bool {
#if os(watchOS)
        // The link to the paired iPhone is a system tunnel, not a VPN
        if usesPairedIPhone(path) {
            return false
        }
#endif
        
        return path.availableInterfaces.contains { interface in
            ["utun", "ipsec", "ppp"].contains { interface.name.hasPrefix($0) }
        }
    }
    
#if os(watchOS)
    /// The connection through the paired iPhone has no interface type of its own and is reported as other
    private func usesPairedIPhone(_ path: NWPath) -> Bool {
        path.usesInterfaceType(.other)
        && ![NWInterface.InterfaceType.wifi, .cellular, .wiredEthernet].contains { path.usesInterfaceType($0) }
    }
#endif
    
#if !os(tvOS)
    /// Details of the current Wi-Fi network are not available on tvOS
    func getWiFiInfo() async {
        let network = await withCheckedContinuation { continuation in
            NEHotspotNetwork.fetchCurrent {
                continuation.resume(returning: $0)
            }
        }
        
        self.liveSsid = network?.ssid
        self.bssid = network?.bssid
#if !os(watchOS)
        self.signalStrength = network?.signalStrength
        self.isSecure = network?.isSecure
        self.didAutoJoin = network?.didAutoJoin
        self.didJustJoin = network?.didJustJoin
        self.isChosenHelper = network?.isChosenHelper
#endif
        self.securityType = network.flatMap { securityTypeString($0.securityType) }
    }
    
    private func securityTypeString(_ type: NEHotspotNetworkSecurityType) -> String? {
        switch type {
        case .WEP: "WEP"
        case .enterprise: "Enterprise"
        case .open: "Open"
        case .personal: "Personal"
        case .unknown: "Unknown"
        @unknown default: nil
        }
    }
#endif
    
    private func networkActiveInterfacesText(_ path: NWPath) -> String {
#if os(watchOS)
        if usesPairedIPhone(path) {
            return "iPhone"
        }
#endif
        
        let interfaces = [
            NWInterface.InterfaceType.wifi,
            .cellular,
            .wiredEthernet,
            .loopback,
            .other
        ]
        .filter { path.usesInterfaceType($0) }
        .map(networkInterfaceTypeText)
        
        if interfaces.isEmpty {
            return "-"
        } else {
            return interfaces.joined(separator: " + ")
        }
    }
    
    private func networkInterfaceTypeText(_ type: NWInterface.InterfaceType) -> String {
        switch type {
        case .other: "Other"
        case .wifi: "Wi-Fi"
        case .cellular: "Cellular"
        case .wiredEthernet: "Wired Ethernet"
        case .loopback: "Loopback"
        @unknown default: "Unknown"
        }
    }
    
    private func networkStatusText(_ status: NWPath.Status) -> String {
        switch status {
        case .satisfied: "Available"
        case .unsatisfied: "Unavailable"
        case .requiresConnection: "Requires connection"
        @unknown default: "Unknown"
        }
    }
    
    private func networkUnsatisfiedReasonText(_ reason: NWPath.UnsatisfiedReason) -> String {
        switch reason {
        case .notAvailable: "Not available"
        case .cellularDenied: "Cellular denied"
        case .wifiDenied: "Wi-Fi denied"
        case .localNetworkDenied: "Local network denied"
        case .vpnInactive: "VPN inactive"
        @unknown default: "Unknown"
        }
    }
    
    @available(anyAppleOS 26, *)
    private func networkLinkQualityText(_ linkQuality: NWPath.LinkQuality) -> String {
        switch linkQuality {
        case .unknown: "Unknown"
        case .minimal: "Minimal"
        case .moderate: "Moderate"
        case .good: "Good"
        @unknown default: "Unknown"
        }
    }
    
    deinit {
        networkMonitorTask?.cancel()
    }
}

#if !os(tvOS)
extension NEHotspotNetwork: @unchecked @retroactive Sendable {}
#endif
