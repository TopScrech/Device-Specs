#if os(iOS)
import ScrechKit

/// The device tile, shown both on the Home screen and at the top of the device specs
struct HomeDeviceTile: View {
    var isNameHidden = false
    
    var body: some View {
        HomeExpandingTile("Device", isNameHidden: isNameHidden) {
            HomeDeviceName()
        } picture: {
            HomeDevicePicture(DeviceVM.hardwareIdentifier)
                .padding(.leading)
        }
    }
}

#Preview {
    HomeDeviceTile()
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .environment(DevicePictureVM())
        .darkSchemePreferred()
}
#endif
