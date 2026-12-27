import SwiftUI

struct SensorsView: View {
    private var orientation = OrientationVM()
    @State private var altimeter = AltimeterVM()
    @State private var activity = ActivityVM()
    
    var body: some View {
        List {
            LocationSensors()
            
            Section("Rotation") {
                LabeledContent("Roll", value: orientation.roll)
                LabeledContent("Pitch", value: orientation.pitch)
                LabeledContent("Yaw", value: orientation.yaw)
#if os(iOS)
                LabeledContent("Orientation", value: orientation.orientation)
#endif
            }
            
            Section("Acceleration") {
                LabeledContent("X Axis", value: orientation.x)
                LabeledContent("Y Axis", value: orientation.y)
                LabeledContent("Z Axis", value: orientation.z)
            }
            
            Section("Altimeter") {
                if let pressure = altimeter.pressureKilo {
                    LabeledContent("Pressure", value: pressure)
                }
                
                LabeledContent("Relative altitude", value: altimeter.relativeAltitude)
                LabeledContent("Absolute altitude", value: altimeter.absoluteAltitude)
            }
            
            MagneticFieldData()
            
            Section("Motion coprocessor") {
                LabeledContent("Activity", value: activity.activity)
                LabeledContent("Confidence", value: activity.confidence)
            }
        }
        .navigationTitle("Sensors")
        .monospacedDigit()
        .onAppear {
            altimeter.onAppear()
            activity.onAppear()
        }
    }
}

#Preview {
    NavigationStack {
        SensorsView()
    }
    .darkSchemePreferred()
}
