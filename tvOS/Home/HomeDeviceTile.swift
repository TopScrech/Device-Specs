import SwiftUI

/// The device tile, shown both on the Home screen and at the top of the device specs
struct HomeDeviceTile: View {
    var isNameHidden = false
    
    var body: some View {
        HomeSummaryTile(
            "Device",
            value: DeviceVM.deviceIdentifier.replacing("generation", with: "gen"),
            detail: Text(verbatim: DeviceVM.hardwareIdentifier),
            isNameHidden: isNameHidden
        )
    }
}
