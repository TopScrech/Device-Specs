import SwiftUI

extension SpeedTestConnectionType {
    var title: Text {
        switch self {
        case .wifi: Text("Wi-Fi")
        case .cellular: Text("Cellular")
        case .ethernet: Text(verbatim: "Ethernet")
        }
    }
    
    var icon: String {
        switch self {
        case .wifi: "wifi"
        case .cellular: "cellularbars"
        case .ethernet: "cable.connector"
        }
    }
}
