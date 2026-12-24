import SwiftUI

struct HomeAccessibilityCard: View {
    var body: some View {
        HomeCardLink {
            AccessibilitySpecs()
        } label: {
            HomeShortcutLabel("Accessibility", icon: "accessibility")
        }
    }
}
