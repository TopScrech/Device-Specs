import SwiftUI

struct HomeTestsCard: View {
    var body: some View {
        HomeCardLink {
            TestList()
        } label: {
            HomeShortcutLabel("Tests", icon: "testtube.2")
        }
    }
}
