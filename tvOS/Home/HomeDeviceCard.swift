import SwiftUI

struct HomeDeviceCard: View {
    var body: some View {
        HomeExpandingCard {
            HomeDeviceTile(isNameHidden: $0)
        } page: {
            DeviceSpecs($0)
        }
    }
}
