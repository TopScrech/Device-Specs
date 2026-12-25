import CoreMotion
import simd

/// Reads the orientation of this iPhone relative to magnetic north, so that two iPhones can be compared
class AttitudeTracker {
    private let motionManager = CMMotionManager()
    
    func start(handler: @escaping @MainActor (simd_quatd) -> Void) {
        guard motionManager.isDeviceMotionAvailable, !motionManager.isDeviceMotionActive else {
            return
        }
        
        motionManager.deviceMotionUpdateInterval = 1 / 30
        
        motionManager.startDeviceMotionUpdates(using: .xMagneticNorthZVertical, to: .main) { motion, _ in
            guard let quaternion = motion?.attitude.quaternion else {
                return
            }
            
            handler(simd_quatd(ix: quaternion.x, iy: quaternion.y, iz: quaternion.z, r: quaternion.w))
        }
    }
    
    func stop() {
        motionManager.stopDeviceMotionUpdates()
    }
}
