import SwiftUI

struct SpeedTestMeasurementView: View {
    private let measurement: SpeedTestMeasurement?
    
    init(_ measurement: SpeedTestMeasurement?) {
        self.measurement = measurement
    }
    
    var body: some View {
        LabeledContent("Speed") {
            SpeedTestValueView(measurement?.speed, unit: "Mbps")
        }
        
        LabeledContent("Latency under load") {
            SpeedTestValueView(measurement?.latency, unit: "ms")
        }
    }
}

#Preview {
    List {
        SpeedTestMeasurementView(.init(speed: 427.9, latency: 38))
    }
    .darkSchemePreferred()
}
