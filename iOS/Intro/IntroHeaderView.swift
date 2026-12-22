#if os(iOS)
import ScrechKit

struct IntroHeaderView: View {
    var body: some View {
        Text(DeviceVM.deviceIdentifier)
            .title2(.bold)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}
#endif
