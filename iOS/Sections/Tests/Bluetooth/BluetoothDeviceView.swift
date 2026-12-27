import ScrechKit

/// Live advertisement data of a device
struct BluetoothDeviceView: View {
    @Environment(BluetoothScanVM.self) private var vm
    
    let id: UUID
    
    var body: some View {
        List {
            if let device = vm.device(id) {
                Section {
                    if let rssi = device.rssi {
                        LabeledContent("Signal strength") {
                            BluetoothSignalView(rssi)
                        }
                    }
                    
                    if let txPower = device.txPower {
                        LabeledContent("Transmit power", value: "\(txPower) dBm")
                    }
                    
                    if let isConnectable = device.isConnectable {
                        LabeledContent("Connectable", value: isConnectable.yesOrNo())
                    }
                    
                    LabeledContent("Last seen") {
                        Text(device.lastSeen, format: .dateTime.hour().minute().second())
                    }
                }
                .monospacedDigit()
                
                Section {
                    NavigationLink {
                        BluetoothPacketListView(id: id)
                            .environment(vm)
                    } label: {
                        LabeledContent("Packets") {
                            Text(device.packetCount, format: .number)
                                .monospacedDigit()
                        }
                    }
                }
                
                Section("Identifier") {
                    BluetoothValueText(device.id.uuidString)
                }
                
                if let manufacturer = device.manufacturer {
                    Section("Manufacturer") {
                        Text(verbatim: manufacturer)
                        
                        if let payload = device.manufacturerPayload {
                            BluetoothValueText(payload.spacedHex)
                        }
                    }
                }
                
                if !device.services.isEmpty {
                    Section("Services") {
                        ForEach(device.services, id: \.self) {
                            // Contains the name of a standard service and the identifier of any other
                            BluetoothValueText($0.description)
                        }
                    }
                }
                
                if !device.serviceData.isEmpty {
                    Section("Service data") {
                        ForEach(device.serviceData.sorted { $0.key.uuidString < $1.key.uuidString }, id: \.key) { service, data in
                            VStack(alignment: .leading) {
                                Text(verbatim: service.description)
                                    .footnote()
                                    .secondary()
                                
                                BluetoothValueText(data.spacedHex)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(vm.device(id)?.name ?? String(localized: "Unnamed device"))
        .navigationBarTitleDisplayMode(.inline)
        .scrollIndicators(.never)
    }
}
