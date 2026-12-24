import SwiftUI
import Device
import OSLog

@Observable
final class SoftwareUpdateVM {
    private(set) var update: SoftwareRelease?
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "SoftwareUpdateVM")
    private var lastCheck: Date?
    private var includedBetas = false
    
    func check(includingBetas: Bool) async {
        if includingBetas != includedBetas {
            includedBetas = includingBetas
            lastCheck = nil
            update = nil
        }
        
        // The home screen asks again each time it reappears
        if let lastCheck, Date().timeIntervalSince(lastCheck) < 3600 {
            return
        }
        
        let checker = SoftwareUpdateChecker(
            system: UIDevice.current.systemName,
            device: Device.current.identifier,
            installed: SoftwareRelease(
                version: UIDevice.current.systemVersion,
                build: SystemVM.buildNumber
            )
        )
        
        do {
            let latest = try await checker.latestUpdate(includingBetas: includingBetas)
            
            guard !Task.isCancelled else {
                return
            }
            
            update = latest
            lastCheck = Date()
        } catch {
            logger.error("Failed to check for software updates: \(error)")
        }
    }
}
