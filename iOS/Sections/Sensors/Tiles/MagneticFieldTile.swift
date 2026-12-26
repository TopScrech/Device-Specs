import SwiftUI

struct MagneticFieldTile: View {
    private let field: MagneticField
    
    init(_ field: MagneticField) {
        self.field = field
    }
    
    var body: some View {
        SensorTile("Magnetic field") {
            SensorAxisRow("Raw X", value: field.x.sensorValue(1, unit: " µT"))
            
            SensorAxisRow("Raw Y", value: field.y.sensorValue(1, unit: " µT"))
            
            SensorAxisRow("Raw Z", value: field.z.sensorValue(1, unit: " µT"))
        }
    }
}
