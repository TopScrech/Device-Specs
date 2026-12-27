import ScrechKit

/// Log of the packets received from a device, newest first
struct BluetoothPacketListView: View {
    @Environment(BluetoothScanVM.self) private var vm
    
    let id: UUID
    
    var body: some View {
        List {
            Section {
                ForEach((vm.device(id)?.packets ?? []).reversed()) {
                    BluetoothPacketRow($0)
                }
            } footer: {
                Text("Only the latest packets are kept. Pause the scan to read them")
            }
        }
        .navigationTitle("Packets")
        .navigationBarTitleDisplayMode(.inline)
        .scrollIndicators(.never)
        .toolbar {
            BluetoothPauseButton()
        }
    }
}
