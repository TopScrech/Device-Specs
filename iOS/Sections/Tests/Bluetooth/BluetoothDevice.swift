import CoreBluetooth

/// Everything a nearby Bluetooth LE device has advertised so far
struct BluetoothDevice: Identifiable {
    private static let packetLimit = 100
    
    /// Assigned by the system, as the real MAC address is never exposed to apps
    let id: UUID
    
    private(set) var name: String?
    private(set) var rssi: Int?
    private(set) var isConnectable: Bool?
    private(set) var txPower: Int?
    private(set) var manufacturerData: Data?
    private(set) var services: [CBUUID] = []
    private(set) var serviceData: [CBUUID: Data] = [:]
    private(set) var packetCount = 0
    
    /// Oldest first, limited to the latest ones
    private(set) var packets: [BluetoothPacket] = []
    
    private(set) var lastSeen = Date.now
    
    init(id: UUID) {
        self.id = id
    }
    
    /// A device may split its data between several packets, so missing values don't clear the known ones
    mutating func update(name: String?, advertisement: [String: Any], rssi: Int) {
        packetCount += 1
        
        let packet = BluetoothPacket(id: packetCount, advertisement: advertisement, rssi: rssi)
        packets.append(packet)
        
        if packets.count > Self.packetLimit {
            packets.removeFirst()
        }
        
        lastSeen = packet.date
        
        // The advertised name is more recent than the one cached by the system
        if let newName = packet.name ?? name, !newName.isEmpty {
            self.name = newName
        }
        
        self.rssi = packet.rssi ?? self.rssi
        isConnectable = packet.isConnectable ?? isConnectable
        txPower = packet.txPower ?? txPower
        manufacturerData = packet.manufacturerData ?? manufacturerData
        
        for service in packet.services where !services.contains(service) {
            services.append(service)
        }
        
        serviceData.merge(packet.serviceData) { $1 }
    }
    
    /// Devices that went silent have most likely left
    func isRecent(at date: Date) -> Bool {
        date.timeIntervalSince(lastSeen) < 15
    }
    
    /// The first two bytes of the manufacturer data, little-endian
    var companyID: UInt16? {
        guard let manufacturerData, manufacturerData.count >= 2 else {
            return nil
        }
        
        let bytes = [UInt8](manufacturerData.prefix(2))
        return UInt16(bytes[1]) << 8 | UInt16(bytes[0])
    }
    
    var manufacturer: String? {
        companyID.map {
            BluetoothCompany.name(of: $0) ?? String(format: "0x%04X", $0)
        }
    }
    
    /// Without the company identifier
    var manufacturerPayload: Data? {
        guard let manufacturerData, manufacturerData.count > 2 else {
            return nil
        }
        
        return manufacturerData.dropFirst(2)
    }
}
