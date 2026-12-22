/// Layers of the headset from front to back
enum VisionIntroLayer: CaseIterable {
    case glass, sensors, boards, optics, frame, seal
    
    /// Position in the exploded view, relative to its centre
    /// The frame and the light seal are deeper, so they get more room
    var offset: Float {
        switch self {
        case .glass: 2.35
        case .sensors: 1.42
        case .boards: 0.49
        case .optics: -0.43
        case .frame: -1.53
        case .seal: -2.7
        }
    }
    
    /// Parts hidden inside the closed headset, removed once it is worn
    var isRemovedWhenWorn: Bool {
        switch self {
        case .glass, .sensors, .boards: true
        case .optics, .frame, .seal: false
        }
    }
}
