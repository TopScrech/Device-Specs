import simd

/// Orientations of both iPhones in the scene (x right, y up, z towards the user)
struct SceneAttitude {
    private static let upright = simd_quatd(ix: 0, iy: 0, iz: 0, r: 1)
    
    /// Converts Core Motion axes (x north, y west, z up) to scene axes with north along -z
    private static let sceneFromReference = simd_quatd(
        simd_double3x3(columns: ([0, 0, -1], [-1, 0, 0], [0, 1, 0]))
    )
    
    private(set) var own = Self.upright
    private(set) var peer = Self.upright
    private(set) var isPeerKnown = false
    
    /// Turns the floor, so that it stays still in the real world
    private(set) var floor = Self.upright
    
    /// Heading compared to magnetic north
    private(set) var heading: Double?
    
    /// Top of the interface in the axes of this iPhone
    private(set) var interfaceTop = SIMD3<Double>(0, 1, 0)
    
    /// Turns the scene, so that ahead is up on the screen in landscape too
    private(set) var screenTurn = Self.upright
    
    /// Both attitudes come from Core Motion with magnetic north as the reference
    ///
    /// - Parameter quarterTurns: Clockwise turns of this iPhone from its portrait orientation
    mutating func update(
        own ownAttitude: simd_quatd,
        peer peerAttitude: simd_quatd?,
        peerYawCorrection: Double = 0,
        quarterTurns: Int = 0
    ) {
        let ownWorld = Self.sceneFromReference * ownAttitude
        
        heading = DeviceHeading.angle(back: ownWorld.act([0, 0, -1]), top: ownWorld.act([0, 1, 0]))
        
        let turn = Double(quarterTurns) * .pi / 2
        interfaceTop = [-sin(turn), cos(turn), 0]
        
        if let heading {
            floor = DeviceHeading.rotation(for: heading)
            
            if let screenHeading = DeviceHeading.angle(
                back: ownWorld.act([0, 0, -1]),
                top: ownWorld.act(interfaceTop)
            ) {
                screenTurn = DeviceHeading.rotation(for: screenHeading - heading)
            }
        }
        
        own = floor * ownWorld
        
        let correction = DeviceHeading.rotation(for: peerYawCorrection)
        peer = peerAttitude.map { correction * floor * Self.sceneFromReference * $0 } ?? Self.upright
        isPeerKnown = peerAttitude != nil
    }
}
