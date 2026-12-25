import SwiftUI

struct HomeDeviceCard: View {
    // Shared by all copies of the tile, so that the picture is there during the whole transition
    @State private var picture = DevicePictureVM()
    
    private var hardwareIdentifier: String {
        DeviceVM.hardwareIdentifier
    }
    
    var body: some View {
        HomeExpandingCard {
            HomeDeviceTile(isNameHidden: $0)
        } page: {
            DeviceSpecs($0)
        }
        .environment(picture)
        .onChange(of: hardwareIdentifier, initial: true) {
            picture.showSaved(hardwareIdentifier)
        }
        .task(id: hardwareIdentifier) {
            await picture.load(hardwareIdentifier)
        }
    }
}

#Preview {
    HomeDeviceCard()
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .darkSchemePreferred()
        .environment(DeviceVM())
}
