import Foundation
import LocalAuthentication

@Observable
final class AuthVM {
    @ObservationIgnored private var context = LAContext()
    
    private(set) var isAuthenticated = false
    private(set) var type = ""
    private(set) var icon = ""
    
    private(set) var errorMessage = ""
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
            errorMessage = error.map { "\($0)" } ?? "Unknown error"
            alertError = true
            return
        }
#endif
    }
    
    private func authenticate() {
#if !os(watchOS)
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "This is a security check reason") { success, error in
            Task { @MainActor in
                if success {
                    self.isAuthenticated = true
                } else if let error = error as? LAError, [.userCancel, .systemCancel, .appCancel].contains(error.code) {
                    return
                } else {
                    self.errorMessage = error.map { "\($0)" } ?? "Unknown error"
                    self.alertError = true
                }
            }
        }
#endif
    }
}
