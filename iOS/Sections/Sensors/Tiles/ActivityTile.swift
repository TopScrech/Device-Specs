import ScrechKit

struct ActivityTile: View {
    @Environment(ActivityVM.self) private var activity
    
    private var icon: String {
        switch activity.activity {
        case "Walking": "figure.walk"
        case "Running": "figure.run"
        case "Automotive": "car.fill"
        case "Cycling": "bicycle"
        default: "figure.stand"
        }
    }
    
    var body: some View {
        SensorTile("Motion coprocessor") {
            Image(systemName: icon)
                .title()
                .secondary()
                .accessibilityHidden(true)
            
            Spacer(minLength: 12)
            
            SensorReading("Activity", value: activity.activity.isEmpty ? nil : activity.activity)
            
            SensorReading("Confidence", value: activity.confidence.isEmpty ? nil : activity.confidence)
        }
    }
}
