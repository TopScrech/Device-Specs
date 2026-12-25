import ScrechKit
import Network
import Device
import OSLog

@Observable
final class NetworkVM {
    static let wifiVersion = Device.current.wifiVersion ?? "Unknown"

    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "NetworkVM")
    private(set) var publicIP = ""
    private(set) var localIP = ""
    private(set) var broadcastAddress = ""
    private(set) var subnetMask = ""
    private(set) var router: String?
    
    /// Local values are shown right away, without waiting for the public IP request
    func getIPAddresses() async {
        getLocalAddresses()
        
        async let getRouter: () = getRouter()
        async let getPublicIP: () = getPublicIP()
        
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
    
    /// Uses the Wi-Fi path, so the router matches the en0 addresses even when another interface is the default
    private func getRouter() async {
        for await path in NWPathMonitor(requiredInterfaceType: .wifi) {
            router = routerAddress(path.gateways)
            return
        }
    }
    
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
    
    private func getLocalAddresses() {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        
        guard getifaddrs(&ifaddr) == 0 else {
            return
        }
        
        defer {
            freeifaddrs(ifaddr)
        }
        
        // Clears the previous values if Wi-Fi is no longer connected
        localIP = ""
        broadcastAddress = ""
        subnetMask = ""
        
        var ptr = ifaddr
        
        while let interface = ptr?.pointee {
            ptr = interface.ifa_next
            
            guard
                let address = interface.ifa_addr,
                address.pointee.sa_family == UInt8(AF_INET),
                String.decodeCString(interface.ifa_name) == "en0"
            else {
                continue
            }
            
            localIP = numericHost(address)
            
            if let netmask = interface.ifa_netmask {
                subnetMask = numericHost(netmask)
            }
            
            // ifa_dstaddr holds the broadcast address on broadcast interfaces
            if interface.ifa_flags & UInt32(IFF_BROADCAST) != 0, let broadcast = interface.ifa_dstaddr {
                broadcastAddress = numericHost(broadcast)
            }
        }
    }
    
    private func numericHost(_ address: UnsafePointer<sockaddr>) -> String {
        var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        
        guard getnameinfo(
            address, socklen_t(address.pointee.sa_len),
            &host, socklen_t(host.count),
            nil, 0, NI_NUMERICHOST
        ) == 0 else {
            return ""
        }
        
        return String.decodeCString(host)
    }
}
