import SwiftUI
import OSLog
import CoreMotion

@Observable
final class HeadphoneMotionVM: NSObject {
    private let motionManager = CMHeadphoneMotionManager()
    private var isMonitoring = false
    
    @ObservationIgnored private var lastUpdate: ContinuousClock.Instant?
    @ObservationIgnored private var needsYawReset = true
    
    /// Whether the tile has anything to offer, as access may be denied after the page has appeared
    private(set) var isAvailable = false
    
    /// Missing until the headphones send a reading
    private(set) var hasMotion = false
    
    // Rotation of the head in degrees
    private(set) var roll = 0.0
    private(set) var pitch = 0.0
    
    /// Measured from an arbitrary direction
    private var measuredYaw = 0.0
    
    /// Measured yaw of the direction that counts as straight ahead
    private var baseYaw = 0.0
    
    /// Turn from straight ahead, from -180 to 180
    var yaw: Double {
        (measuredYaw - baseYaw).remainder(dividingBy: 360)
    }
    
    func onAppear() {
        guard !isMonitoring else {
            return
        }
        
        isMonitoring = true
        updateAvailability()
        
        guard isAvailable else {
            return
        }
        
        motionManager.delegate = self
        startUpdates()
    }
    
    /// Restarts the updates when the headphones stop sending readings without disconnecting
    func recoverStalledUpdates() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(1))
            
            guard !Task.isCancelled, let lastUpdate, lastUpdate.duration(to: .now) > .seconds(3) else {
                continue
            }
            
            Logger().warning("Headphone motion stalled, restarting updates")
            
            // Leaves the new updates time to begin
            self.lastUpdate = .now
            
            // The new updates may be measured from another direction
            needsYawReset = true
            
            motionManager.stopDeviceMotionUpdates()
            startUpdates()
        }
    }
    
    private func startUpdates() {
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, error in
            if let error {
                Logger().error("Failed to update headphone motion: \(error)")
                self?.updateAvailability()
            }
            
            if let motion {
                self?.updateMotion(motion)
            }
        }
    }
    
    /// Makes the current direction of the head the new straight ahead
    func resetYaw() {
        baseYaw = measuredYaw
    }
    
    private func updateAvailability() {
        let status = CMHeadphoneMotionManager.authorizationStatus()
        
        isAvailable = motionManager.isDeviceMotionAvailable && status != .denied && status != .restricted
    }
    
    private func updateMotion(_ motion: CMDeviceMotion) {
        let attitude = motion.attitude
        
        roll = attitude.roll * 180 / .pi
        pitch = attitude.pitch * 180 / .pi
        measuredYaw = attitude.yaw * 180 / .pi
        lastUpdate = .now
        
        if needsYawReset {
            needsYawReset = false
            resetYaw()
        }
        
        if !hasMotion {
            hasMotion = true
        }
    }
    
    @MainActor
    deinit {
        motionManager.stopDeviceMotionUpdates()
    }
}

extension HeadphoneMotionVM: CMHeadphoneMotionManagerDelegate {
    func headphoneMotionManagerDidDisconnect(_ manager: CMHeadphoneMotionManager) {
        hasMotion = false
        needsYawReset = true
        lastUpdate = nil
    }
}
