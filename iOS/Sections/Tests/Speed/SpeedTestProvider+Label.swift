import SwiftUI

extension SpeedTestProvider {
    var title: String {
        switch self {
        case .cloudflare: "Cloudflare"
        case .apple: "Apple"
        case .mLab: "M-Lab"
        }
    }
    
    var privacyNote: Text {
        switch self {
        case .cloudflare: Text("The test connects to Cloudflare, which can see your IP address")
        case .apple: Text("The test connects to Apple, which can see your IP address")
        case .mLab: Text("M-Lab publishes your test results and IP address")
        }
    }
}
