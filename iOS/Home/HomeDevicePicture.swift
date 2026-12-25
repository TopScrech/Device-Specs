#if os(iOS)
import ScrechKit

/// Apple's picture of the device model
struct HomeDevicePicture: View {
    @Environment(DevicePictureVM.self) private var vm
    
    private let hardwareIdentifier: String
    
    init(_ hardwareIdentifier: String) {
        self.hardwareIdentifier = hardwareIdentifier
    }
    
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
        }
    }
}

#Preview {
    @Previewable @State var vm = DevicePictureVM()
    
    HomeDevicePicture("iPhone19,4")
        .environment(vm)
        .darkSchemePreferred()
        .task {
            await vm.load("iPhone19,4")
        }
}
#endif
