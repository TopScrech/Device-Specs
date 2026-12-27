import Foundation

/// Gestures and changes of the live preview
enum CameraPreviewEvent {
    /// Has the location in the view and on the sensor
    case focus(location: CGPoint, point: CGPoint, isLocked: Bool)
    
    case pinchBegan, pinchChanged(scale: Double)
    case panBegan, panChanged(offset: Double)
    case rotated(isPortrait: Bool)
}
