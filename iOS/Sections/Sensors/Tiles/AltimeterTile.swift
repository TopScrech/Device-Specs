import ScrechKit

struct AltimeterTile: View {
    @Environment(AltimeterVM.self) private var altimeter
    
    var body: some View {
        SensorTile("Altimeter") {
            HStack {
                Group {
                    if let pressure = altimeter.pressureKilo {
                        SensorReading("Pressure", value: pressure)
                    }
                    
                    SensorReading("Relative altitude", value: altimeter.relativeAltitude)
                    
                    SensorReading("Absolute altitude", value: altimeter.absoluteAltitude)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        // Outside of the tile, which is a single element for VoiceOver
        .overlay(alignment: .topTrailing) {
            Button {
                altimeter.resetRelativeAltitude()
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
