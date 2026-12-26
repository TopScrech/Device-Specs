struct SpeedTestMeasurement: Codable, Equatable {
    /// Megabits per second
    let speed: Double
    
    /// Milliseconds, measured while the connection is busy
    let latency: Double?
    
    let history: [SpeedTestSample]
}
