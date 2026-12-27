import ScrechKit

struct BluetoothPacketRow: View {
    private let packet: BluetoothPacket
    
    init(_ packet: BluetoothPacket) {
        self.packet = packet
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(verbatim: "#\(packet.id)")
                    .bold()
                
                Text(
                    packet.date,
                    format: .dateTime.hour().minute().second().secondFraction(.fractional(3))
                )
                .secondary()
                
                Spacer()
                
                if let rssi = packet.rssi {
                    BluetoothSignalView(rssi)
                }
            }
            .footnote()
            .monospacedDigit()
            
            if let name = packet.name {
                BluetoothPacketField("Name", value: name)
            }
            
            if let manufacturerData = packet.manufacturerData {
                BluetoothPacketField("Manufacturer data", value: manufacturerData.spacedHex)
            }
            
            if !packet.services.isEmpty {
                BluetoothPacketField("Services", value: packet.services.map(\.description).joined(separator: "\n"))
            }
            
            if !packet.solicitedServices.isEmpty {
                BluetoothPacketField(
                    "Solicited services",
                    value: packet.solicitedServices.map(\.description).joined(separator: "\n")
                )
            }
            
            if !packet.serviceData.isEmpty {
                BluetoothPacketField(
                    "Service data",
                    value: packet.serviceData
                        .sorted { $0.key.uuidString < $1.key.uuidString }
                        .map { "\($0.key.description): \($0.value.spacedHex)" }
                        .joined(separator: "\n")
                )
            }
            
            if let txPower = packet.txPower {
                BluetoothPacketField("Transmit power", value: "\(txPower) dBm")
            }
            
            if let isConnectable = packet.isConnectable {
                BluetoothPacketField("Connectable", value: isConnectable.yesOrNo())
            }
        }
    }
}
