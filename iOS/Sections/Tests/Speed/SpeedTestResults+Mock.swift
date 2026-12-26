import Foundation

extension SpeedTestResults {
    /// Finished test of a fast connection, for the previews and debug settings
    static let mock = SpeedTestResults(
        latency: LatencyStats([6.8, 7.9, 7, 6.5, 7.4, 7]),
        download: SpeedTestMeasurement(speed: 3724, latency: 11, history: mockHistory(speed: 3724)),
        upload: SpeedTestMeasurement(speed: 893, latency: 6, history: mockHistory(speed: 893)),
        provider: .cloudflare,
        server: "Amsterdam (AMS)",
        connection: SpeedTestConnection(type: .wifi, name: "Home Wi-Fi"),
        dataUsed: 3_040_000_000
    )
    
    /// Speeds up at first and then fluctuates around the given speed
    private static func mockHistory(speed: Double) -> [SpeedTestSample] {
        (0...60).map {
            let time = Double($0) / 10
            let rampUp = 1 - exp(-time * 2.5)
            let noise = sin(time * 4) * 0.04 + sin(time * 9) * 0.03
            
            return SpeedTestSample(time: time, speed: speed * rampUp * (1 + noise))
        }
    }
}
