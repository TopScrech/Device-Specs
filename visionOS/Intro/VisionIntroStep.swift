import SwiftUI

/// Specs called out on the exploded view, in the order they appear
enum VisionIntroStep: CaseIterable {
    case camera, processor, memory, storage, display, battery
    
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
}
