import ScrechKit

struct BluetoothTestView: View {
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var vm = BluetoothScanVM()
    
    var body: some View {
        Group {
            switch vm.state {
            case .preparing:
                ProgressView()
                
            case .ready:
                BluetoothDeviceListView()
                
            case .denied:
                ContentUnavailableView {
                    Label("Bluetooth access is denied", systemImage: "antenna.radiowaves.left.and.right.slash")
                } description: {
                    Text("Allow Bluetooth access in Settings to run this test")
                } actions: {
#if !os(watchOS)
                    Button("Go to Settings") {
                        openSettings()
                    }
                    .buttonStyle(.borderedProminent)
#endif
                }
                
            case .poweredOff:
                ContentUnavailableView(
                    "Bluetooth is off",
                    systemImage: "antenna.radiowaves.left.and.right.slash",
                    description: Text("Turn on Bluetooth to scan for nearby devices")
                )
                
            case .unsupported:
                ContentUnavailableView("Unsupported", systemImage: "antenna.radiowaves.left.and.right.slash")
            }
        }
        .navigationTitle("Bluetooth")
        .environment(vm)
        // Not stopped on disappear, as the opened device needs live data too
        // The scan ends with the view model once the test is closed
        .onAppear {
            vm.start()
        }
        .onChange(of: scenePhase) {
            switch scenePhase {
            case .active: vm.start()
            case .background: vm.stop()
            default: break
            }
        }
    }
}

#Preview {
    NavigationStack {
        BluetoothTestView()
    }
    .darkSchemePreferred()
}
