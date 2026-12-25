import ScrechKit

struct HomeDeviceCard: View {
    @Environment(DeviceVM.self) private var device
    
    private var name: String {
        DeviceVM.deviceIdentifier.replacing("generation", with: "gen")
    }
    
    var body: some View {
        HomeCardLink {
            DeviceSpecs()
                .environment(device)
        } label: {
            HStack(alignment: .top) {
                VStack(alignment: .leading) {
                    HomeCardHeader("Device")
                    
                    Spacer(minLength: 16)
                    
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
                .frame(maxWidth: .infinity, alignment: .leading)
                
                HomeDevicePicture(DeviceVM.hardwareIdentifier)
                    .padding(.leading)
            }
        }
    }
}

#Preview {
    NavigationStack {
        HomeDeviceCard()
            .fixedSize(horizontal: false, vertical: true)
            .padding()
    }
    .darkSchemePreferred()
    .environment(DeviceVM())
}
