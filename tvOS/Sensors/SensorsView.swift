import ScrechKit

struct SensorsView: View {
    @State private var location = LocationVM()
    
    var body: some View {
        List {
            Section("Location") {
                LabeledContent("Latitude", value: location.latitude?.sensorValue(6, unit: "°") ?? "-")
                    .focusableRow()
                
                LabeledContent("Longitude", value: location.longitude?.sensorValue(6, unit: "°") ?? "-")
                    .focusableRow()
                
                if location.isDenied {
                    Button("Go to Settings") {
                        openSettings()
                    }
                }
            }
            .monospacedDigit()
        }
        .navigationTitle("Sensors")
        .onAppear {
            location.start()
        }
    }
}

#Preview {
    NavigationStack {
        SensorsView()
    }
    .darkSchemePreferred()
}
