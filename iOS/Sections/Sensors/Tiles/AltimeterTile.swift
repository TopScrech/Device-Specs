import ScrechKit

struct AltimeterTile: View {
    @Environment(AltitudeVM.self) private var altitude
    @Environment(PressureVM.self) private var pressure
    
    var body: some View {
        SensorTile("Altimeter") {
            HStack {
                Group {
                    if let pressure = pressure.pressureKilo {
                        SensorReading("Pressure", value: pressure)
                    }
                    
                    SensorReading("Relative altitude", value: altitude.relativeAltitude)
                    
                    SensorReading("Absolute altitude", value: altitude.absoluteAltitude)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        // Outside of the tile, which is a single element for VoiceOver
        .overlay(alignment: .topTrailing) {
            Button {
                altitude.resetRelativeAltitude()
            } label: {
                Text("Reset")
                    .footnote(.bold)
                    .padding()
                    .contentShape(.rect)
            }
            .accessibilityHint("Relative altitude")
        }
    }
}
