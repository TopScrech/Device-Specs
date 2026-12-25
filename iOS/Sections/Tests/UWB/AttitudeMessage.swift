import simd

/// Orientation relative to magnetic north, model and movement of an iPhone, sent to the other iPhone
struct AttitudeMessage: Codable {
    let x, y, z, w: Double
    let shape: DeviceShape?
    
    /// Missing while the camera cannot follow the movement
    let motion: PeerMotion?
    
    /// Missing in older versions of the app
    let state: DirectionState?
    
    /// Clock of the sender, messages can arrive in a wrong order
    let time: Double?
    
    init(_ attitude: simd_quatd, shape: DeviceShape, motion: PeerMotion?, state: DirectionState, time: Double) {
        x = attitude.imag.x
        y = attitude.imag.y
        z = attitude.imag.z
        w = attitude.real
        self.shape = shape
        self.motion = motion
        self.state = state
        self.time = time
    }
    
    var attitude: simd_quatd? {
        let quaternion = simd_quatd(ix: x, iy: y, iz: z, r: w)
        
        guard quaternion.length > 0.5, quaternion.length.isFinite else {
            return nil
        }
        
        return quaternion.normalized
    }
}
