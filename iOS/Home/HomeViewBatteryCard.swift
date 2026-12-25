import SwiftUI

struct HomeViewBatteryCard: View {
    var body: some View {
        HomeExpandingCard {
            HomeBatteryTile(isNameHidden: $0)
        } page: {
            BatterySpecs($0)
        }
    }
}

#Preview {
    HomeViewBatteryCard()
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .environment(BatteryVM())
        .darkSchemePreferred()
}
