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
    
    /// Point in phone units: x is 0...1 across the width, y is 0...IntroBlueprint.height along the length
    var anchor: CGPoint {
        switch self {
        case .display: CGPoint(x: 0.7, y: 1.2)
        case .processor: CGPoint(x: 0.495, y: 0.275)
        case .memory: CGPoint(x: 0.81, y: 0.27)
        case .storage: CGPoint(x: 0.19, y: 0.28)
        case .camera: IntroBlueprint.lensCenters[0]
        case .battery: CGPoint(x: 0.7, y: 1.65)
        }
    }
    
    /// Height of the anchor above its layer, in phone units
    var elevation: CGFloat {
        switch self {
        case .display: 0
        case .processor: 0.06
        case .memory, .storage: 0.035
        case .camera: 0.09
        case .battery: 0.05
        }
    }
    
    /// Label position below the top of its layer, in the empty corners around the drawing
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
