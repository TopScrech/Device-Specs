import Foundation

extension SpeedTestProvider {
    var title: String {
        switch self {
        case .cloudflare: "Cloudflare"
        case .apple: "Apple"
        case .mLab: "M-Lab"
        }
    }
}
