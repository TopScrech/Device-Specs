import Foundation

/// Finished test in the history
struct SpeedTestRecord: Codable, Identifiable {
    var id = UUID()
    var date = Date.now
    let results: SpeedTestResults
}
