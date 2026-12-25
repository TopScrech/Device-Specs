import Device

/// Tells the other iPhone which model to draw
struct DeviceShape: Codable, Equatable {
    let identifier: String
    
    /// Only the iPhone Duo can be unfolded
    var isUnfolded = false
    
    /// Angle between each half of a foldable and a flat surface, in radians
    var bend = 0.0
    
    static let current = DeviceShape(identifier: Device.current.identifier)
    
    /// Used until the other iPhone introduces itself
    static let unknown = DeviceShape(identifier: "iPhone19,3")
    
    func hasSameModel(as other: DeviceShape) -> Bool {
        identifier == other.identifier && isUnfolded == other.isUnfolded
    }
}
