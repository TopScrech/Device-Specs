import SwiftUI

/// How far an iPhone is in finding the direction, both iPhones show it to each other
enum DirectionState: String, Codable {
    case unsupported, cameraDenied, cameraStarting, needsLight, cameraReady, directionFound
    
    var isCameraReady: Bool {
        self == .cameraReady || self == .directionFound
    }
    
    var title: LocalizedStringResource {
        switch self {
        case .unsupported: "Direction unavailable"
        case .cameraDenied: "Allow the camera in Settings"
        case .cameraStarting: "Point the camera at the room"
        case .needsLight: "More light is needed"
        case .cameraReady: "Camera ready"
        case .directionFound: "Direction found"
        }
    }
    
    var icon: String {
        switch self {
        case .unsupported, .cameraDenied: "exclamationmark.triangle.fill"
        case .cameraStarting: "camera.viewfinder"
        case .needsLight: "lightbulb.fill"
        case .cameraReady: "camera.fill"
        case .directionFound: "checkmark.circle.fill"
        }
    }
    
    var color: Color {
        isCameraReady ? .green : .orange
    }
}
