import ScrechKit

struct DisplayBrightnessCard: View {
    @State private var brightness = DisplayVM.brightness ?? 0
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            LabeledContent("Brightness") {
                Text(verbatim: "\(Int(brightness))%")
                    .monospacedDigit()
            }
            
            Slider(value: $brightness, in: 0...100, step: 5) {
                Text("Brightness")
            } minimumValueLabel: {
                Image(systemName: "sun.min")
                    .secondary()
            } maximumValueLabel: {
                Image(systemName: "sun.max")
                    .secondary()
            }
        }
        .homeCard()
        .onChange(of: brightness) { _, newValue in
            DisplayVM.setBrightness(newValue)
        }
        .task {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification) {
                withAnimation {
                    brightness = DisplayVM.brightness ?? 0
                }
            }
        }
    }
}

#Preview {
    DisplayBrightnessCard()
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .darkSchemePreferred()
}
