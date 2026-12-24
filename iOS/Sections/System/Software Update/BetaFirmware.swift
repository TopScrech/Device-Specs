import Foundation

/// AppleDB entry for a single build
nonisolated struct BetaFirmware: Decodable {
    let deviceMap: [String]
}
