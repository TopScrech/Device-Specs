import Foundation

extension SpeedTestHistory {
    /// Separate from the saved history, for the previews and debug settings
    static var mock: SpeedTestHistory {
        var cellular = SpeedTestResults.mock
        cellular.connection = SpeedTestConnection(type: .cellular, name: "5G")
        cellular.download = SpeedTestMeasurement(speed: 427.9, latency: 38, history: cellular.download?.history ?? [])
        cellular.upload = SpeedTestMeasurement(speed: 64, latency: 52, history: cellular.upload?.history ?? [])
        cellular.dataUsed = 291_000_000
        
        var unnamed = SpeedTestResults.mock
        unnamed.connection = SpeedTestConnection(type: .wifi, name: nil)
        
        return SpeedTestHistory(mock: [
            SpeedTestRecord(results: .mock),
            SpeedTestRecord(date: .now.addingTimeInterval(-7200), results: cellular),
            SpeedTestRecord(date: .now.addingTimeInterval(-200_000), results: unnamed)
        ])
    }
}
