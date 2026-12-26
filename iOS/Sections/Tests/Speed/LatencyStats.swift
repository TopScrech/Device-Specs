/// Summary of round trips in milliseconds
nonisolated struct LatencyStats: Codable {
    let median: Double
    
    /// Average difference between neighboring samples, missing if there is nothing to compare
    let jitter: Double?
    
    init?(_ samples: [Double]) {
        guard !samples.isEmpty else {
            return nil
        }
        
        median = samples.sorted()[samples.count / 2]
        
        let differences = zip(samples, samples.dropFirst()).map { abs($0 - $1) }
        jitter = differences.isEmpty ? nil : differences.reduce(0, +) / Double(differences.count)
    }
}
