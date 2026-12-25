import simd

/// Position of an iPhone relative to an anchor that both iPhones can find in the room
struct SharedPosition: Codable {
    let anchor: String
    let x, y, z: Double
    
    init(anchor: String, position: SIMD3<Double>) {
        self.anchor = anchor
        x = position.x
        y = position.y
        z = position.z
    }
    
    var position: SIMD3<Double> {
        [x, y, z]
    }
}
