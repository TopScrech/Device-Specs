import CoreBluetooth

/// Content of a single advertisement, as the system doesn't expose its raw bytes
struct BluetoothPacket: Identifiable {
    /// Position among the packets of the same device, starting from 1
    let id: Int
    let date: Date
    let rssi: Int?
    let name: String?
    let isConnectable: Bool?
    let txPower: Int?
    let manufacturerData: Data?
    let services: [CBUUID]
    let solicitedServices: [CBUUID]
    let serviceData: [CBUUID: Data]
    
    init(id: Int, advertisement: [String: Any], rssi: Int, date: Date = .now) {
        self.id = id
        self.date = date
        
        // 127 is reported when the signal strength can't be read
        self.rssi = rssi == 127 ? nil : rssi
        
        name = advertisement[CBAdvertisementDataLocalNameKey] as? String
        isConnectable = (advertisement[CBAdvertisementDataIsConnectable] as? NSNumber)?.boolValue
        txPower = (advertisement[CBAdvertisementDataTxPowerLevelKey] as? NSNumber)?.intValue
        manufacturerData = advertisement[CBAdvertisementDataManufacturerDataKey] as? Data
        
        services = [CBAdvertisementDataServiceUUIDsKey, CBAdvertisementDataOverflowServiceUUIDsKey]
            .flatMap { advertisement[$0] as? [CBUUID] ?? [] }
        
        solicitedServices = advertisement[CBAdvertisementDataSolicitedServiceUUIDsKey] as? [CBUUID] ?? []
        serviceData = advertisement[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data] ?? [:]
    }
}
