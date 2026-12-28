import SwiftUI

/// Separate from the section, so that frequent readings don't update the button while it is pressed
struct HeadphoneMotionReadings: View {
    @Environment(HeadphoneMotionVM.self) private var headphones
    
    var body: some View {
        HeadDrawing(
            roll: headphones.roll,
            pitch: headphones.pitch,
            yaw: headphones.yaw
        )
        .padding(.vertical, 4)
        
        LabeledContent("Roll", value: headphones.roll.sensorValue(1, unit: "°"))
        LabeledContent("Pitch", value: headphones.pitch.sensorValue(1, unit: "°"))
        LabeledContent("Yaw", value: headphones.yaw.sensorValue(1, unit: "°"))
    }
}

#Preview {
    List {
        HeadphoneMotionReadings()
    }
    .environment(HeadphoneMotionVM())
    .darkSchemePreferred()
}
