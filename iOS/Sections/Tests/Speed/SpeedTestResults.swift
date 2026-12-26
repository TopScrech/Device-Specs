struct SpeedTestResults: Codable {
    var latency: LatencyStats?
    var download: SpeedTestMeasurement?
    var upload: SpeedTestMeasurement?
    /// Missing in the tests saved before there was a choice, all of them used Cloudflare
    var provider: SpeedTestProvider?
    var server: String?
    var connection: SpeedTestConnection?
    var dataUsed: Int64 = 0
}
