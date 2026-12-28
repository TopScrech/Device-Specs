import ScrechKit
import Network
import OSLog

@Observable
final class NetworkVM {
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "NetworkVM")
    private(set) var publicIP = ""
    /// On tvOS these are the addresses of the active interface, which can also be Ethernet
    private(set) var wifi = InterfaceAddresses()
#if os(iOS)
    private(set) var cellular = InterfaceAddresses()
#endif
    private(set) var router: String?
    
    /// Local values are shown right away, without waiting for the public IP request
    func getIPAddresses() async {
#if os(tvOS)
        async let getRouter: () = getActiveInterface()
#else
        wifi = InterfaceAddresses(interface: "en0")
        
        async let getRouter: () = getRouter()
#endif
        async let getPublicIP: () = getPublicIP()
        
#if os(iOS)
        await getCellularAddresses()
#endif
        
        _ = await (getRouter, getPublicIP)
    }
    
    private func getPublicIP() async {
        guard let url = URL(string: "https://bluewindsolution.com/tools/getpublicip.php") else {
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard (response as? HTTPURLResponse)?.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            
            let ip = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Captive portals can answer with a web page and a successful status
            guard IPv4Address(ip) != nil || IPv6Address(ip) != nil else {
                throw URLError(.cannotParseResponse)
            }
            
            publicIP = ip
        } catch {
            guard !Task.isCancelled else {
                return
            }
            
            publicIP = ""
            logger.error("Failed to fetch public IP: \(error)")
        }
    }
    
#if os(tvOS)
    /// Interface names differ between Apple TV models, so the name comes from the current path
    private func getActiveInterface() async {
        for await path in NWPathMonitor() {
            let interface = path.availableInterfaces.first { [.wifi, .wiredEthernet].contains($0.type) }
            wifi = interface.map { InterfaceAddresses(interface: $0.name) } ?? InterfaceAddresses()
            router = routerAddress(path.gateways)
            return
        }
    }
#else
    /// Uses the Wi-Fi path, so the router matches the en0 addresses even when another interface is the default
    private func getRouter() async {
        for await path in NWPathMonitor(requiredInterfaceType: .wifi) {
            router = routerAddress(path.gateways)
            return
        }
    }
#endif
    
    /// Prefers IPv4, since IPv6 gateways are usually link-local addresses
    private func routerAddress(_ gateways: [NWEndpoint]) -> String? {
        var ipv6: String?
        
        for case .hostPort(let host, _) in gateways {
            switch host {
            case .ipv4(let address):
                return "\(address)"
                
            case .ipv6(let address):
                ipv6 = ipv6 ?? "\(address)"
                
            default:
                break
            }
        }
        
        return ipv6
    }
#if os(iOS)
    
    /// The interface name comes from the cellular path, since it can differ between SIMs
    private func getCellularAddresses() async {
        for await path in NWPathMonitor(requiredInterfaceType: .cellular) {
            let interface = path.availableInterfaces.first { $0.type == .cellular }
            cellular = interface.map { InterfaceAddresses(interface: $0.name) } ?? InterfaceAddresses()
            return
        }
    }
#endif
}
