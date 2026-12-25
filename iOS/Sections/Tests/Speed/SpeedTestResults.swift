struct SpeedTestResults {
    var latency: LatencyStats?
    var download: SpeedTestMeasurement?
    var upload: SpeedTestMeasurement?
    var server: String?
    var dataUsed: Int64 = 0
}
