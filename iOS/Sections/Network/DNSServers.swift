import Foundation
import CResolv

/// Reads the DNS servers of the system resolver
enum DNSServers {
    static func fetch() -> [String] {
        var state: __res_9_state = .init()
        
        guard res_9_ninit(&state) == 0 else {
            return []
        }
        
        defer {
            res_9_ndestroy(&state)
        }
        
        var servers = [res_9_sockaddr_union](repeating: .init(), count: Int(MAXNS))
        let count = Int(res_9_getservers(&state, &servers, MAXNS))
        
        return servers.prefix(count).compactMap(numericHost)
    }
    
    private static func numericHost(_ server: res_9_sockaddr_union) -> String? {
        withUnsafeBytes(of: server) { bytes in
            guard
                let address = bytes.baseAddress?.assumingMemoryBound(to: sockaddr.self),
                address.pointee.sa_len > 0
            else {
                return nil
            }
            
            var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            
            guard getnameinfo(
                address, socklen_t(address.pointee.sa_len),
                &host, socklen_t(host.count),
                nil, 0, NI_NUMERICHOST
            ) == 0 else {
                return nil
            }
            
            return String.decodeCString(host)
        }
    }
}
