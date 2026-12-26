import UIKit
import Device

extension IntroModel {
    /// A foldable is folded, which puts its back and front cameras on a single body
    static let currentFolded: IntroModel = {
        // Only the iPhone Duo has an outer display
        if DisplayVM.displays.contains(where: { $0.role == .outer }) {
            return .duoClosed
        }
        
        return .device(.current, isPad: UIDevice.current.userInterfaceIdiom == .pad)
    }()
}
