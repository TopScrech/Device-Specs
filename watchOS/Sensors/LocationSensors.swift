import SwiftUI

struct LocationSensors: View {
    @State private var location = LocationVM()
    
    var body: some View {
        Section("Location") {
            LabeledContent("Latitude", value: formatted(location.latitude, decimals: 6))
            LabeledContent("Longitude", value: formatted(location.longitude, decimals: 6))
            
            HeadingRow("True heading", heading: location.trueHeading)
            HeadingRow("Magnetic heading", heading: location.magneticHeading)
            
            LabeledContent("Heading accuracy", value: formatted(location.headingAccuracy, decimals: 2, unit: "°"))
        }
        .onAppear {
            location.onAppear()
        }
    }
    
    private func formatted(_ value: Double?, decimals: Int, unit: String = "") -> String {
        guard let value else {
            return "-"
        }
        
        return value.formatted(.number.precision(.fractionLength(decimals))) + unit
    }
}

#Preview {
    List {
        LocationSensors()
    }
    .darkSchemePreferred()
}
