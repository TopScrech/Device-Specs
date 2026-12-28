import SwiftUI

struct BluetoothDeviceListView: View {
    @Environment(BluetoothScanVM.self) private var vm
    
    var body: some View {
        @Bindable var vm = vm
        let devices = vm.filteredDevices
        
        List {
            Section {
                // The list reorders as the signals change, so pausing makes it easier to pick a device
                BluetoothPauseButton()
                
                Toggle("Only with a name", isOn: $vm.isNamedOnly)
                
                LabeledContent("Devices") {
                    Text(devices.count, format: .number)
                        .monospacedDigit()
                }
                .focusableRow()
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
        .animation(.default, value: devices.map(\.id))
    }
}
