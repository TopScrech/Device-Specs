#if os(iOS)
import ScrechKit

struct HomeDeviceName: View {
    private var name: String {
        DeviceVM.deviceIdentifier.replacing("generation", with: "gen")
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            // Names such as "iPad Pro 12.9-inch (6th gen)" still have to shrink a lot to fit
            Text(name)
                .title(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.3)
            
            Text(DeviceVM.hardwareIdentifier)
                .footnote()
                .secondary()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}

#Preview {
    HomeDeviceName()
        .darkSchemePreferred()
}
#endif
