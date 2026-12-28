import SwiftUI
import WatchKit

/// System volume, changed with the Digital Crown
struct VolumeControl: WKInterfaceObjectRepresentable {
    func makeWKInterfaceObject(context: Context) -> WKInterfaceVolumeControl {
        let control = WKInterfaceVolumeControl(origin: .local)
        control.focus()
        
        return control
    }
    
    func updateWKInterfaceObject(_ control: WKInterfaceVolumeControl, context: Context) {}
}
