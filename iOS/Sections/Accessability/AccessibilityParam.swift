import SwiftUI

struct AccessibilityParam: Identifiable {
    let id = UUID()
    
    let name: LocalizedStringResource
    let isEnabled: Bool?
    
    init(_ name: LocalizedStringResource, isEnabled: Bool? = nil) {
        self.name = name
        self.isEnabled = isEnabled
    }
}
