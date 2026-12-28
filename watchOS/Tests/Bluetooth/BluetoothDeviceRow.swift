import ScrechKit

/// Signal strength has its own line, as the name takes the whole width
struct BluetoothDeviceRow: View {
    private let device: BluetoothDevice
    private let isRecent: Bool
    
    init(_ device: BluetoothDevice, isRecent: Bool) {
        self.device = device
        self.isRecent = isRecent
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            if let name = device.name {
                Text(verbatim: name)
            } else {
                Text("Unnamed device")
                    .secondary()
            }
            
            if let manufacturer = device.manufacturer {
                Text(verbatim: manufacturer)
                    .footnote()
                    .secondary()
            }
            
            if let rssi = device.rssi {
                BluetoothSignalView(rssi)
            }
        }
        .lineLimit(1)
        .opacity(isRecent ? 1 : 0.4)
        .accessibilityElement(children: .combine)
    }
}
