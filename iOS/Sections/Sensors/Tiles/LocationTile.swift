import SwiftUI

struct LocationTile: View {
    @Environment(LocationVM.self) private var location
    
    var body: some View {
        SensorTile("Location") {
            VStack(alignment: .leading, spacing: 6) {
                SensorReading("Latitude", value: location.latitude?.sensorValue(6, unit: "°"))
                
                SensorReading("Longitude", value: location.longitude?.sensorValue(6, unit: "°"))
            }
        }
    }
}
