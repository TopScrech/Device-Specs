import AVFoundation

/// One physical camera, so that every lens can be tested separately
struct CameraLens: Identifiable, Equatable {
    let device: AVCaptureDevice
    
    /// Magnification relative to the main camera on the same side
    let zoom: Double
    
    var id: String {
        device.uniqueID
    }
    
    var isMain: Bool {
        device.deviceType == .builtInWideAngleCamera
    }
    
    /// Magnifications without upscaling, such as 2× made of the center of a 48 MP sensor
    var nativeZooms: [Double] {
        let factors = Set(device.formats.flatMap(\.secondaryNativeResolutionZoomFactors))
        
        return [zoom] + factors.sorted().map {
            zoom * Double($0)
        }
    }
    
    static func available(at position: AVCaptureDevice.Position) -> [Self] {
        let devices = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera, .builtInUltraWideCamera, .builtInTelephotoCamera],
            mediaType: .video,
            position: position
        ).devices
        
        let main = devices.first {
            $0.deviceType == .builtInWideAngleCamera
        }
        
        let systemZooms = systemZooms(at: position)
        
        return devices
            .map {
                Self(device: $0, zoom: systemZooms[$0.uniqueID] ?? opticalZoom(of: $0, relativeTo: main))
            }
            .sorted {
                $0.zoom < $1.zoom
            }
    }
    
    /// The same values as in the Camera app, known only for lenses that are part of a combined camera
    private static func systemZooms(at position: AVCaptureDevice.Position) -> [String: Double] {
        let combined = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInTripleCamera, .builtInDualWideCamera, .builtInDualCamera],
            mediaType: .video,
            position: position
        ).devices.first
        
        guard let combined else {
            return [:]
        }
        
        let factors = [1] + combined.virtualDeviceSwitchOverVideoZoomFactors.map(\.doubleValue)
        let lenses = Array(zip(combined.constituentDevices, factors))
        
        guard let main = lenses.first(where: { $0.0.deviceType == .builtInWideAngleCamera }) else {
            return [:]
        }
        
        return lenses.reduce(into: [:]) {
            $0[$1.0.uniqueID] = $1.1 / main.1
        }
    }
    
    private static func opticalZoom(of device: AVCaptureDevice, relativeTo main: AVCaptureDevice?) -> Double {
        guard let main, main.widestFieldOfView > 0, device.widestFieldOfView > 0 else {
            return 1
        }
        
        return tan(main.widestFieldOfView * .pi / 360) / tan(device.widestFieldOfView * .pi / 360)
    }
}
