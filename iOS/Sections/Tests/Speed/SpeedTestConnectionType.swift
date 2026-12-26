import Network

enum SpeedTestConnectionType: String, Codable {
    case wifi, cellular, ethernet
    
    /// Missing if there is no connection
    init?(_ path: NWPath) {
        guard path.status == .satisfied else {
            return nil
        }
        
        if path.usesInterfaceType(.wifi) {
            self = .wifi
        } else if path.usesInterfaceType(.cellular) {
            self = .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            self = .ethernet
        } else {
            return nil
        }
    }
}
