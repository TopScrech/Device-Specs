import SwiftUI

struct AccessibilityParam: Identifiable {
    let name: LocalizedStringResource
    let icon: String
    let isEnabled: Bool
    
    var id: String {
        name.key
    }
    
    init(_ name: LocalizedStringResource, icon: String, isEnabled: Bool) {
        self.name = name
        self.icon = icon
        self.isEnabled = isEnabled
    }
}
