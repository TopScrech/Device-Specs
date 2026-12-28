import SwiftUI

struct HomeDeviceCard: View {
    @Environment(DeviceVM.self) private var device
    
    var body: some View {
        HomeSummaryCard(
            "Device",
            value: DeviceVM.deviceIdentifier.replacing("generation", with: "gen"),
            detail: Text(verbatim: DeviceVM.hardwareIdentifier),
            icon: "appletv.fill"
        ) {
            DeviceSpecs()
                .environment(device)
        }
    }
}
