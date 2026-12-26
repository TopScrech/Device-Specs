import SwiftUI

struct AccessibilityGroup: Identifiable {
    let title: LocalizedStringResource
    let params: [AccessibilityParam]
    
    var id: String {
        title.key
    }
    
    init(_ title: LocalizedStringResource, params: [AccessibilityParam]) {
        self.title = title
        self.params = params
    }
}
