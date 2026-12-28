import ScrechKit

/// Shows how the head is turned while headphones with motion sensors are worn
struct HeadphoneMotionTile: View {
    @Environment(HeadphoneMotionVM.self) private var headphones
    
    var body: some View {
        if headphones.hasMotion {
            SensorTile("Headphones") {
                HeadDrawing(
                    roll: headphones.roll,
                    pitch: headphones.pitch,
                    yaw: headphones.yaw
                )
                
                Spacer(minLength: 12)
                
                SensorAxisRow("Roll", value: headphones.roll.sensorValue(1, unit: "°"))
                
                SensorAxisRow("Pitch", value: headphones.pitch.sensorValue(1, unit: "°"))
                
                SensorAxisRow("Yaw", value: headphones.yaw.sensorValue(1, unit: "°"))
            }
            // Outside of the tile, which is a single element for VoiceOver
            .overlay(alignment: .topTrailing) {
                Button("Reset", systemImage: "arrow.counterclockwise", action: headphones.resetYaw)
                    .labelStyle(.iconOnly)
                    .footnote(.bold)
                    .padding()
                    .contentShape(.rect)
                    .accessibilityHint("Yaw")
            }
        } else {
            SensorStatusTile(
                "Headphones",
                icon: "airpodsmax",
                value: String(localized: "Not connected")
            )
        }
    }
}
