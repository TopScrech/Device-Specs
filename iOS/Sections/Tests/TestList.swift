import ScrechKit

struct TestList: View {
    @State private var sheetCamera = false
    
    var body: some View {
        List {
            Section {
                AuthTest()
            }
            
            Button("Camera", systemImage: "camera") {
                sheetCamera = true
            }
            .foregroundStyle(.foreground)
            
            ColorTestList()
            
            TorchTest()
            
            ListLink("Haptic feedback", icon: "hand.tap") {
                HapticTests()
            }
            
            Section {
                NavigationLink(value: NavDestinations.toUwbTest) {
                    Label("Ultra Wideband", systemImage: "location.viewfinder")
                }
                .disabled(!DeviceCapabilities.isUltraWidebandAvailable)
                .foregroundStyle(.primary)
            } footer: {
                if !DeviceCapabilities.isUltraWidebandAvailable {
                    Text("This device is not UWB-capable")
                }
            }
        }
        .navigationTitle("Tests")
        .scrollIndicators(.never)
        .sheet($sheetCamera) {
            CameraTest()
        }
    }
}

#Preview {
    NavigationStack {
        TestList()
    }
    .darkSchemePreferred()
}
