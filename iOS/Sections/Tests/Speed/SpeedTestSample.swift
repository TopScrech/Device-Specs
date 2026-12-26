/// Speed at a moment of the transfer, a point of the chart
struct SpeedTestSample: Codable, Equatable {
    /// Seconds since the start of the transfer
    let time: Double
    
    /// Megabits per second
    let speed: Double
}
