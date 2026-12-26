import SwiftUI

struct ActivityTile: View {
    @Environment(ActivityVM.self) private var activity
    
    var body: some View {
        SensorTile("Motion coprocessor") {
            VStack(alignment: .leading, spacing: 6) {
                SensorReading("Activity", value: activity.activity.isEmpty ? nil : activity.activity)
                
                SensorReading("Confidence", value: activity.confidence.isEmpty ? nil : activity.confidence)
            }
        }
    }
}
