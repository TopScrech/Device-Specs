import SwiftUI
import CoreMotion

@Observable
final class OrientationVM {
    static let updateInterval = 0.1
    
    private var motionManager = CMMotionManager()
    @ObservationIgnored private var orientationNotificationTask: Task<Void, Never>?
    private var isMonitoring = false
    
    private(set) var hasMotion = false
    
    // Rotation in degrees
    private(set) var roll = 0.0
    private(set) var pitch = 0.0
    private(set) var yaw = 0.0
    
    // Acceleration in g, without gravity
    private(set) var x = 0.0
    private(set) var y = 0.0
    private(set) var z = 0.0
    
    private(set) var orientation = ""
    
    func onAppear() {
        guard !isMonitoring else {
            return
        }
        
        isMonitoring = true
        startFetchingMotionData()
        listenToDeviceOrientation()
    }
    
    /// Reports motion along the axes of a view instead of the hardware ones
    func follow(_ view: UIView) {
        if #available(iOS 27, *) {
            motionManager.deviceMotionBody = view
        }
    }
    
    private func startFetchingMotionData() {
        guard motionManager.isDeviceMotionAvailable else {
            return
        }
        
        motionManager.deviceMotionUpdateInterval = Self.updateInterval
        
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else {
                return
            }
            
            let attitude = motion.attitude
            let acceleration = motion.userAcceleration
            
            self.hasMotion = true
            
            self.roll = attitude.roll * 180 / .pi
            self.pitch = attitude.pitch * 180 / .pi
            self.yaw = attitude.yaw * 180 / .pi
            
            self.x = acceleration.x
            self.y = acceleration.y
            self.z = acceleration.z
        }
    }
    
    private func listenToDeviceOrientation() {
        UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        updateOrientation(UIDevice.current.orientation)
        
        orientationNotificationTask = Task { @MainActor [weak self] in
            for await _ in NotificationCenter.default.notifications(named: UIDevice.orientationDidChangeNotification) {
                self?.updateOrientation(UIDevice.current.orientation)
            }
        }
    }
    
    private func updateOrientation(_ deviceOrientation: UIDeviceOrientation) {
        switch deviceOrientation {
        case .portrait:
            orientation = "Portrait"
            
        case .portraitUpsideDown:
            orientation = "Portrait Upside Down"
            
        case .landscapeLeft:
            orientation = "Landscape Left"
            
        case .landscapeRight:
            orientation = "Landscape Right"
            
        case .faceUp:
            orientation = "Face Up"
            
        case .faceDown:
            orientation = "Face Down"
            
        default:
            orientation = "Unknown"
        }
    }
    
    @MainActor
    deinit {
        orientationNotificationTask?.cancel()
        motionManager.stopDeviceMotionUpdates()
        UIDevice.current.endGeneratingDeviceOrientationNotifications()
    }
}
