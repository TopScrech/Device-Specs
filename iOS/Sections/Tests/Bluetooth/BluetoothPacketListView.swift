import ScrechKit

/// Log of the packets received from a device, newest first
struct BluetoothPacketListView: View {
    @Environment(BluetoothScanVM.self) private var vm
    
    let id: UUID
    
    var body: some View {
        List {
#if os(tvOS)
            BluetoothPauseButton()
#endif
            
            Section {
                ForEach((vm.device(id)?.packets ?? []).reversed()) {
                    BluetoothPacketRow($0)
                        .focusableRow()
                }
            } footer: {
                Text("Only the latest packets are kept. Pause the scan to read them")
            }
        }
        .navigationTitle("Packets")
#if !os(tvOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
        .scrollIndicators(.never)
#if !os(tvOS)
        .toolbar {
            BluetoothPauseButton()
        }
#endif
    }
}
