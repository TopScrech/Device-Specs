import CoreBluetooth

@Observable
final class BluetoothScanVM: NSObject {
    /// Strongest signal first, devices that went silent last
    private(set) var devices: [BluetoothDevice] = []
    private(set) var state = BluetoothScanState.preparing
    private(set) var isPaused = false
    private(set) var updatedAt = Date.now
    
    var search = ""
    var isNamedOnly = false
    
    var filteredDevices: [BluetoothDevice] {
        devices.filter { device in
            if isNamedOnly && device.name == nil {
                return false
            }
            
            guard !search.isEmpty else {
                return true
            }
            
            return [device.name, device.manufacturer, device.id.uuidString]
                .compactMap(\.self)
                .contains { $0.localizedStandardContains(search) }
        }
    }
    
    @ObservationIgnored private var central: CBCentralManager?
    
    /// Packets arrive many times per second, so they are collected here and shown once per second
    @ObservationIgnored private var discovered: [UUID: BluetoothDevice] = [:]
    @ObservationIgnored private var refreshTask: Task<Void, Never>?
    
    /// Creating the manager asks for the Bluetooth permission
    func start() {
        if central == nil {
            // The delegate relies on the callbacks being delivered on the main queue
            central = CBCentralManager(
                delegate: self,
                queue: .main,
                options: [CBCentralManagerOptionShowPowerAlertKey: false]
            )
        }
        
        scanIfPossible()
    }
    
    func stop() {
        refreshTask?.cancel()
        refreshTask = nil
        
        if central?.state == .poweredOn {
            central?.stopScan()
        }
    }
    
    func togglePause() {
        isPaused.toggle()
        
        if isPaused {
            stop()
        } else {
            start()
        }
    }
    
    func device(_ id: UUID) -> BluetoothDevice? {
        devices.first { $0.id == id }
    }
    
    private func scanIfPossible() {
        guard let central, central.state == .poweredOn, !isPaused, refreshTask == nil else {
            return
        }
        
        central.scanForPeripherals(
            withServices: nil,
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: true]
        )
        
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                self?.refresh()
                
                // Holds no reference to the view model, so that leaving the test ends the scan
                try? await Task.sleep(for: .seconds(1))
                
                if self == nil {
                    return
                }
            }
        }
    }
    
    private func refresh() {
        let now = Date.now
        updatedAt = now
        
        devices = discovered.values.sorted {
            let isFirstRecent = $0.isRecent(at: now)
            
            if isFirstRecent != $1.isRecent(at: now) {
                return isFirstRecent
            }
            
            let firstSignal = $0.rssi ?? .min
            let secondSignal = $1.rssi ?? .min
            
            if firstSignal != secondSignal {
                return firstSignal > secondSignal
            }
            
            return $0.id.uuidString < $1.id.uuidString
        }
    }
}

extension BluetoothScanVM: @preconcurrency CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        state = switch central.state {
        case .poweredOn: .ready
        case .poweredOff: .poweredOff
        case .unauthorized: .denied
        case .unsupported: .unsupported
        default: .preparing
        }
        
        if state == .ready {
            scanIfPossible()
        } else {
            stop()
        }
    }
    
    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        discovered[peripheral.identifier, default: .init(id: peripheral.identifier)].update(
            name: peripheral.name,
            advertisement: advertisementData,
            rssi: RSSI.intValue
        )
    }
}
