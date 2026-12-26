import Foundation
import Network

/// Addresses assigned to a network interface, such as en0
struct InterfaceAddresses {
    private(set) var ipv4 = ""
    private(set) var subnetMask = ""
    private(set) var broadcast = ""
    private(set) var ipv6: [String] = []
    
    init() {}
    
    /// Values stay empty if the interface is not connected
    init(interface name: String) {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        
        guard getifaddrs(&ifaddr) == 0 else {
            return
        }
        
        defer {
            freeifaddrs(ifaddr)
        }
        
        var ptr = ifaddr
        
        while let interface = ptr?.pointee {
            ptr = interface.ifa_next
            
            guard
                let address = interface.ifa_addr,
                String.decodeCString(interface.ifa_name) == name
            else {
                continue
            }
            
            switch Int32(address.pointee.sa_family) {
            case AF_INET:
                ipv4 = Self.numericHost(address)
                
                if let netmask = interface.ifa_netmask {
                    subnetMask = Self.numericHost(netmask)
                }
                
                // ifa_dstaddr holds the broadcast address on broadcast interfaces
                if interface.ifa_flags & UInt32(IFF_BROADCAST) != 0, let destination = interface.ifa_dstaddr {
                    broadcast = Self.numericHost(destination)
                }
                
            case AF_INET6:
                let host = Self.numericHost(address)
                
                // Every interface has a link-local address, even without an IPv6 connection
                if let address = IPv6Address(host), !address.isLinkLocal {
                    ipv6.append(host)
                }
                
            default:
                break
            }
        }
    }
    
    private static func numericHost(_ address: UnsafePointer<sockaddr>) -> String {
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
