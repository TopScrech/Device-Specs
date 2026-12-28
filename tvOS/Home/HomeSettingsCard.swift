import SwiftUI

struct HomeSettingsCard: View {
    var body: some View {
        HomeCardLink {
            SettingsView()
        } label: {
            HomeShortcutLabel("Settings", icon: "gear")
        }
    }
}
