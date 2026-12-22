#if os(iOS)
import SwiftUI
import Device

extension IntroModel {
    static func device(_ device: Device, isPad: Bool) -> IntroModel {
        let display = device.display
        let native = display == nil ? nativeSize : nil
        let resolution = CGSize(width: display?.resolution.width ?? 0, height: display?.resolution.height ?? 0)
        let size = native ?? resolution
        let ppi = CGFloat(display?.ppi ?? (isPad ? 264 : 460))
        let pixels = CGSize(width: min(size.width, size.height), height: max(size.width, size.height))
        let hardware = isPad ? IntroHardware.iPad(device.identifier) : IntroHardware.iPhone(device.identifier)
        
        // Devices released after this version of the app look like the latest known ones
        let template = isPad ? IntroHardware.iPadPro13 : .iPhone18ProMax
        
        return IntroModel(
            hardware ?? template.resized(toScreen: pixels, ppi: ppi),
            pixels: pixels,
            ppi: ppi,
            hasLightning: device.dockConnector == .lightning,
            hasMagSafe: device.has(.magSafe) || (hardware == nil && !isPad),
            hasWirelessCharging: device.has(.wirelessCharging)
        )
    }
    
    private static var nativeSize: CGSize? {
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.screen.nativeBounds.size }
            .first
    }
}
#endif
