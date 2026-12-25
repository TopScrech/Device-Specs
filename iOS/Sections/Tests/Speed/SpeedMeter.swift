/// Turns the amount of transferred data into a speed in megabits per second
nonisolated struct SpeedMeter {
    private struct Sample {
        let time: Double
        let bytes: Int64
    }
    
    /// Connections speed up gradually, so the beginning would lower the result
    private static let warmUp = 1.5
    private static let window = 1.0
    
    private var samples = [Sample(time: 0, bytes: 0)]
    
    mutating func add(bytes: Int64, at time: Double) {
        samples.append(Sample(time: time, bytes: bytes))
    }
    
    /// Speed over the last second
    var current: Double {
        guard let last = samples.last else {
            return 0
        }
        
        return speed(since: last.time - Self.window)
    }
    
    /// Average speed without the warm-up, which is cut down for the transfers that hit the data limit early
    var average: Double {
        guard let last = samples.last else {
            return 0
        }
        
        return speed(since: min(Self.warmUp, last.time * 0.4))
    }
    
    private func speed(since time: Double) -> Double {
        guard
            let first = samples.first(where: { $0.time >= time }),
            let last = samples.last,
            last.time > first.time
        else {
            return 0
        }
        
        return Double(last.bytes - first.bytes) * 8 / (last.time - first.time) / 1_000_000
    }
}
