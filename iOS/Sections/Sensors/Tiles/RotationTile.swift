import SwiftUI

/// Works as a bubble level while the device lies flat
struct RotationTile: View {
    @Environment(OrientationVM.self) private var orientation
    
    /// Tilt in degrees that moves the bubble to the edge
    private let maxTilt = 45.0
    
    private var isLevel: Bool {
        orientation.hasMotion && abs(orientation.roll) < 2 && abs(orientation.pitch) < 2
    }
    
    var body: some View {
        SensorTile("Rotation") {
            // A bubble moves towards the raised side
            SensorDotDial(
                x: -orientation.roll / maxTilt,
                y: orientation.pitch / maxTilt,
                tint: isLevel ? .green : .primary
            )
            
            Spacer(minLength: 12)
            
            SensorAxisRow("Roll", value: orientation.roll.sensorValue(1, unit: "°"))
            
            SensorAxisRow("Pitch", value: orientation.pitch.sensorValue(1, unit: "°"))
            
            SensorAxisRow("Yaw", value: orientation.yaw.sensorValue(1, unit: "°"))
        }
    }
}
