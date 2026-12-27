import ScrechKit

struct BluetoothDeviceRow: View {
    private let device: BluetoothDevice
    private let isRecent: Bool
    
    init(_ device: BluetoothDevice, isRecent: Bool) {
        self.device = device
        self.isRecent = isRecent
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                if let name = device.name {
                    Text(verbatim: name)
                } else {
                    Text("Unnamed device")
                        .secondary()
                }
                
                Text(verbatim: device.manufacturer ?? device.id.uuidString)
                    .footnote()
                    .secondary()
            }
            .lineLimit(1)
            
            Spacer()
            
            if let rssi = device.rssi {
                BluetoothSignalView(rssi)
            }
        }
        .opacity(isRecent ? 1 : 0.4)
        .accessibilityElement(children: .combine)
    }
}
