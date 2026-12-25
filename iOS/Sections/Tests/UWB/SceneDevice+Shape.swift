import Device

extension SceneDevice {
    /// Uses the same measurements as the intro
    init(_ shape: DeviceShape) {
        let device = Device(identifier: shape.identifier)
        let isFoldable = device.displays?.contains { $0.role == .outer } ?? false
        
        if isFoldable {
            self.init(
                shape.isUnfolded ? .duoOpen : .duoClosed,
                millimeters: 84.1,
                depth: shape.isUnfolded ? 5.48 : 11.3
            )
        } else {
            let hardware = IntroHardware.iPhone(shape.identifier) ?? .iPhone18ProMax
            
            self.init(
                .device(device, isPad: false),
                millimeters: Double(hardware.width),
                depth: Double(hardware.depth)
            )
        }
    }
}
