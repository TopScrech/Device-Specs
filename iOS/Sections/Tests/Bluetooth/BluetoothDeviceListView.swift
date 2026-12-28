import ScrechKit

struct BluetoothDeviceListView: View {
    @Environment(BluetoothScanVM.self) private var vm
    
    var body: some View {
        @Bindable var vm = vm
        let devices = vm.filteredDevices
        
        List {
            Section {
                Toggle("Only with a name", isOn: $vm.isNamedOnly)
                
                LabeledContent("Devices") {
                    Text(devices.count, format: .number)
                        .monospacedDigit()
                }
            } footer: {
#if os(visionOS)
                Text("visionOS hides MAC addresses and iBeacon packets from apps")
#else
                Text("iOS hides MAC addresses and iBeacon packets from apps")
#endif
            }
            
            Section {
                ForEach(devices) { device in
                    NavigationLink {
                        BluetoothDeviceView(id: device.id)
                            .environment(vm)
                    } label: {
                        BluetoothDeviceRow(device, isRecent: device.isRecent(at: vm.updatedAt))
                    }
                }
            }
        }
        .searchable(text: $vm.search)
        .scrollIndicators(.never)
        .animation(.default, value: devices.map(\.id))
        .toolbar {
            BluetoothPauseButton()
        }
    }
}
