#if os(iOS)
import ScrechKit

/// Apple's picture of the device model
struct HomeDevicePicture: View {
    private let hardwareIdentifier: String
    
    init(_ hardwareIdentifier: String) {
        self.hardwareIdentifier = hardwareIdentifier
    }
    
    @State private var vm = DevicePictureVM()
    
    @ScaledMetric private var width = 76.0
    @ScaledMetric private var height = 112.0
    
    private var isPad: Bool {
        hardwareIdentifier.hasPrefix("iPad")
    }
    
    var body: some View {
        if !DevicePictureLocator.urls(for: hardwareIdentifier).isEmpty {
            ZStack {
                if let image = vm.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else if vm.hasFailed {
                    Image(systemName: isPad ? "ipad" : "iphone")
                        .largeTitle()
                        .secondary()
                }
            }
            // The pictures have wide empty margins on both sides
            .frame(width: width, height: height)
            .clipped()
            .accessibilityHidden(true)
            .onChange(of: hardwareIdentifier, initial: true) {
                vm.showSaved(hardwareIdentifier)
            }
            .task(id: hardwareIdentifier) {
                await vm.load(hardwareIdentifier)
            }
        }
    }
}

#Preview {
    HStack {
        HomeDevicePicture("iPhone19,7")
        HomeDevicePicture("iPhone19,4")
        HomeDevicePicture("iPad17,4")
    }
    .darkSchemePreferred()
}
#endif
