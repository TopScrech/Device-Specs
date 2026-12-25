import simd

/// Movement of an iPhone in its own camera-tracked world
struct PeerMotion: Codable {
    /// Changes when the tracked world starts over
    let world: Int
    let x, y, z: Double
    
    /// Turn between the tracked world and magnetic north
    let northOffset: Double?
    
    init(world: Int, position: SIMD3<Double>, northOffset: Double?) {
        self.world = world
        x = position.x
        y = position.y
        z = position.z
        self.northOffset = northOffset
    }
    
    var position: SIMD3<Double>? {
        let position = SIMD3(x, y, z)
        
        // Also filters out values that are not finite
        return simd_length(position) < 10_000 ? position : nil
    }
}
