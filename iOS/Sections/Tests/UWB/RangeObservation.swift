import simd

/// Distance measured by UWB while both iPhones knew their own positions
struct RangeObservation {
    var own: SIMD3<Double>
    var peer: SIMD3<Double>
    var distance: Double
    
    /// Measurements averaged while neither iPhone moved
    var count = 1.0
    
    /// Meters both iPhones had walked in total, tracking drifts along the way
    let path: Double
}
