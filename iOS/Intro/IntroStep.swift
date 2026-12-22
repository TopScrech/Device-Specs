#if os(iOS)
import SwiftUI

/// Specs called out on the exploded view, in the order they appear
enum IntroStep: CaseIterable {
    case display, processor, memory, storage, camera, battery
    
    var category: String {
        switch self {
        case .display: String(localized: "Display")
        case .processor: String(localized: "Processor")
        case .memory: String(localized: "Memory")
        case .storage: String(localized: "Storage")
        case .camera: String(localized: "Camera")
        case .battery: String(localized: "Battery")
        }
    }
    
    /// 0 is the display, 1 the logic board and battery, 2 the back housing
    var layer: Int {
        switch self {
        case .display: 0
        case .processor, .memory, .storage, .battery: 1
        case .camera: 2
        }
    }
    
    /// Label position below the top of its layer, in the empty corners around the drawing of an iPhone 18 Pro Max
    var labelOffset: CGFloat {
        switch self {
        case .display: 0.95
        case .processor: 0.42
        case .storage: 0.1
        case .memory: 0.72
        case .battery: 1.08
        case .camera: 0.2
        }
    }
    
    var side: IntroSide {
        switch self {
        case .processor, .storage, .camera: .left
        case .display, .memory, .battery: .right
        }
    }
}
#endif
