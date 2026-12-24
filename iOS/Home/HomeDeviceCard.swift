import SwiftUI

struct HomeDeviceCard: View {
    @Environment(DeviceVM.self) private var device
    
    var body: some View {
        HomeViewCard("Device", value: DeviceVM.deviceIdentifier, detail: Text(DeviceVM.hardwareIdentifier)) {
            DeviceSpecs()
                .environment(device)
        }
    }
}
