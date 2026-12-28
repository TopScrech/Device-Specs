import SwiftUI

/// The system tile, shown both on the Home screen and at the top of the system specs
struct HomeSystemTile: View {
    var isNameHidden = false
    
    var body: some View {
        HomeExpandingTile("System", isNameHidden: isNameHidden) {
            HomeSystemVersion()
        } picture: {
            EmptyView()
        }
    }
}
