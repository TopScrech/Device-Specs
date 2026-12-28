import SwiftUI

nonisolated enum SpeakerOutput: Identifiable {
    case left, both, right, earpiece
    
    var id: Self {
        self
    }
    
#if !os(watchOS)
    /// Only iPhones have an earpiece
    @MainActor static var available: [Self] {
        UIDevice.current.userInterfaceIdiom == .phone ? [.left, .both, .right, .earpiece] : [.left, .both, .right]
    }
#endif
    
    var title: LocalizedStringKey {
        switch self {
        case .left: "Left"
        case .both: "Both"
        case .right: "Right"
        case .earpiece: "Earpiece"
        }
    }
    
    /// Stereo position from -1 for the left channel to 1 for the right one
    var pan: Float {
        switch self {
        case .left: -1
        case .right: 1
        case .both, .earpiece: 0
        }
    }
}
