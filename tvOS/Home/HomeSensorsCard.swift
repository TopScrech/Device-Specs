import SwiftUI

struct HomeSensorsCard: View {
    var body: some View {
        HomeCardLink {
            SensorsView()
        } label: {
            HomeShortcutLabel("Sensors", icon: "barometer")
        }
    }
}
