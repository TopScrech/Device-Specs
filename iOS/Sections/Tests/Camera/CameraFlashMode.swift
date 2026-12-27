import SwiftUI
import AVFoundation

enum CameraFlashMode: CaseIterable, Identifiable {
    case auto, on, off
    
    var id: Self { self }
    
    var title: LocalizedStringKey {
        switch self {
        case .auto: "Auto"
        case .on: "On"
        case .off: "Off"
        }
    }
    
    var icon: String {
        switch self {
        case .auto: "bolt.badge.automatic.fill"
        case .on: "bolt.fill"
        case .off: "bolt.slash.fill"
        }
    }
    
    var captureMode: AVCaptureDevice.FlashMode {
        switch self {
        case .auto: .auto
        case .on: .on
        case .off: .off
        }
    }
}
