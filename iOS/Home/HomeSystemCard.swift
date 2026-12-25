import SwiftUI

struct HomeSystemCard: View {
    var body: some View {
        HomeExpandingCard {
            HomeSystemTile(isNameHidden: $0)
        } page: {
            SystemSpecs($0)
        }
    }
}
