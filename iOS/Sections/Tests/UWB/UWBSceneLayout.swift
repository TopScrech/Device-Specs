import simd

enum UWBSceneLayout {
    /// Radius of the visible area in scene units
    static let radius = 2.2
    
    /// Visible distances in meters, each one is also drawn as a ring
    static let ranges = [0.5, 1, 2, 5, 10, 20, 50, 100]
    
    private static let straightAhead = SIMD3<Double>(0, 0, -1)
    
    /// Real offset of the other iPhone from this one, in meters
    ///
    /// The iPhone is placed straight ahead while its direction is unknown
    static func peerOffset(distance: Double?, direction: SIMD3<Double>?) -> SIMD3<Double> {
        (direction ?? straightAhead) * (distance ?? 0)
    }
    
    /// Picks the closest zoom level that fits the distance
    ///
    /// Zooms in with a margin, so that the scene does not flicker between two levels
    static func range(for distance: Double, current: Double?) -> Double {
        let fitting = ranges.first { $0 >= distance } ?? distance
        
        guard let current, fitting < current, distance > fitting * 0.8 else {
            return fitting
        }
        
        return ranges.first { $0 > fitting } ?? fitting
    }
}
