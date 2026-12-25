import Foundation
import LocalAuthentication

@Observable
final class AuthVM {
    @ObservationIgnored private var context = LAContext()
    
    private(set) var isAuthenticated = false
    private(set) var type = ""
    private(set) var icon = ""
    
    private(set) var errorMessage = ""
    private(set) var canRetry = false
    var alertError = false
    
    init() {
        getBiometryType()
    }
    
    private func getBiometryType() {
        switch context.biometryType {
        case .faceID:
            icon = "faceid"
            type = "Face ID"
            
        case .touchID:
            icon = "touchid"
            type = "Touch ID"
            
        case .opticID:
            icon = "opticid"
            type = "Optic ID"
            
        case .none:
            icon = ""
            type = "None"
            
        default:
            icon = ""
            type = "Unknown"
        }
    }
    
    func checkAvailability() {
#if !os(watchOS)
        // A context stays unlocked after a success, so reusing it would pass without asking again
        context = LAContext()
        isAuthenticated = false
        
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            authenticate()
        } else {
            show(error)
        }
#endif
    }
    
    private func authenticate() {
#if !os(watchOS)
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "This is a security check reason") { success, error in
            Task { @MainActor in
                if success {
                    self.isAuthenticated = true
                } else if let error = error as? LAError, [.userCancel, .userFallback, .systemCancel, .appCancel].contains(error.code) {
                    return
                } else {
                    self.show(error)
                }
            }
        }
#endif
    }
    
#if !os(watchOS)
    private func show(_ error: (any Error)?) {
        let code = (error as? LAError)?.code
        canRetry = code == .authenticationFailed
        
        errorMessage = switch code {
        case .authenticationFailed:
            String(localized: "\(type) didn't recognize you after several attempts")
            
        case .biometryLockout:
            String(localized: "\(type) is locked after too many attempts. Lock the device, unlock it with the passcode and try again")
            
        case .biometryNotEnrolled:
            String(localized: "\(type) isn't set up. You can do it in Settings")
            
        default:
            error?.localizedDescription ?? String(localized: "Unknown error")
        }
        
        alertError = true
    }
#endif
}
