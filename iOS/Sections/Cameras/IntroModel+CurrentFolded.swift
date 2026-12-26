import UIKit
import Device

extension IntroModel {
    /// A foldable is folded, which puts its back and front cameras on a single body
    static let currentFolded: IntroModel = {
        if DisplayVM.isFoldable {
            return .duoClosed
        }
        
        return .device(.current, isPad: UIDevice.current.userInterfaceIdiom == .pad)
    }()
}
