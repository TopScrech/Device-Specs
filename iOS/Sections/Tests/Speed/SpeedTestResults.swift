struct SpeedTestResults: Codable {
    var latency: LatencyStats?
    var download: SpeedTestMeasurement?
    var upload: SpeedTestMeasurement?
    var server: String?
    var connection: SpeedTestConnection?
    var dataUsed: Int64 = 0
}
