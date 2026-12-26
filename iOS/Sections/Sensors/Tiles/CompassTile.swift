import ScrechKit

struct CompassTile: View {
    @Environment(LocationVM.self) private var location
    
    private var trueHeading: String {
        // Rounded before wrapping, so that 359.6 becomes 0 instead of 360
        location.trueHeading.map { "\(Int($0.rounded()) % 360)°" } ?? "-"
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                HomeCardHeader("True heading")
                
                Text(trueHeading)
                    .largeTitle(.bold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                
                Spacer(minLength: 12)
                
                VStack(alignment: .leading, spacing: 6) {
                    SensorReading("Magnetic heading", value: location.magneticHeading?.sensorValue(1, unit: "°"))
                    
                    SensorReading("Heading accuracy", value: location.headingAccuracy?.sensorValue(1, unit: "°"))
                }
            }
            
            Spacer(minLength: 12)
            
            CompassDial(location.trueHeading ?? location.magneticHeading)
        }
        .homeCard()
        .accessibilityElement(children: .combine)
    }
}
