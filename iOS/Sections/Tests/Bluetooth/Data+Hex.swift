import Foundation

extension Data {
    var spacedHex: String {
        map { String(format: "%02X", $0) }
            .joined(separator: " ")
    }
}
