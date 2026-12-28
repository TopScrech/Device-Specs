import CoreMotion
import OSLog

/// Depth and temperature are only measured under water, the surface pressure is always available
@Observable
final class WaterVM: NSObject {
    static var isAvailable: Bool {
        CMWaterSubmersionManager.waterSubmersionAvailable
    }
    
    private(set) var isSubmerged = false
    private(set) var depth: Measurement<UnitLength>?
    private(set) var temperature: Measurement<UnitTemperature>?
    private(set) var pressure: Measurement<UnitPressure>?
    private(set) var surfacePressure: Measurement<UnitPressure>?
    private(set) var isDenied = false
    
    var isFailed = false
    
    @ObservationIgnored private var manager: CMWaterSubmersionManager?
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "WaterVM")
    
    func start() {
        guard manager == nil, Self.isAvailable else {
            return
        }
        
        let manager = CMWaterSubmersionManager()
        self.manager = manager
        
        // Starts the updates and asks for the permission
        manager.delegate = self
    }
    
    func stop() {
        manager?.delegate = nil
        manager = nil
    }
    
    private func setSubmerged(_ isSubmerged: Bool) {
        self.isSubmerged = isSubmerged
        
        if !isSubmerged {
            temperature = nil
        }
    }
    
    private func fail(_ error: any Error) {
        logger.error("Water test failed: \(error)")
        
        if [.denied, .restricted].contains(CMWaterSubmersionManager.authorizationStatus) {
            isDenied = true
        } else {
            isFailed = true
        }
    }
}

extension WaterVM: CMWaterSubmersionManagerDelegate {
    nonisolated func manager(_ manager: CMWaterSubmersionManager, didUpdate event: CMWaterSubmersionEvent) {
        let isSubmerged = event.state == .submerged
        
        Task { @MainActor [weak self] in
            self?.setSubmerged(isSubmerged)
        }
    }
    
    nonisolated func manager(_ manager: CMWaterSubmersionManager, didUpdate measurement: CMWaterSubmersionMeasurement) {
        let depth = measurement.depth
        let pressure = measurement.pressure
        let surfacePressure = measurement.surfacePressure
        
        Task { @MainActor [weak self] in
            self?.depth = depth
            self?.pressure = pressure
            self?.surfacePressure = surfacePressure
        }
    }
    
    nonisolated func manager(_ manager: CMWaterSubmersionManager, didUpdate measurement: CMWaterTemperature) {
        let temperature = measurement.temperature
        
        Task { @MainActor [weak self] in
            self?.temperature = temperature
        }
    }
    
    nonisolated func manager(_ manager: CMWaterSubmersionManager, errorOccurred error: any Error) {
        Task { @MainActor [weak self] in
            self?.fail(error)
        }
    }
}
