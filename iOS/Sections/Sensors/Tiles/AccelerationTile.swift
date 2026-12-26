import SwiftUI

struct AccelerationTile: View {
    @Environment(OrientationVM.self) private var orientation
    
    var body: some View {
        SensorTile("Acceleration") {
            SensorDotDial(x: orientation.x, y: orientation.y, tint: .orange)
            
            Spacer(minLength: 12)
            
            SensorAxisRow("X Axis", value: orientation.x.sensorValue(2, unit: " g"))
            
            SensorAxisRow("Y Axis", value: orientation.y.sensorValue(2, unit: " g"))
            
            SensorAxisRow("Z Axis", value: orientation.z.sensorValue(2, unit: " g"))
        }
    }
}
