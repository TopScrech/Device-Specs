import ScrechKit

#if os(iOS)
@available(iOS 27.1, *)
struct HingeSpecsView: View {
    @State private var hinge: DeviceHinge?
    @State private var hasReceivedContext = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hinge")
                .headline()
            
            if let hinge {
                LabeledContent("Current angle") {
                    Text("\(hinge.angle.degrees, format: .number.precision(.fractionLength(0...1)))°")
                        .monospacedDigit()
                }

                Divider()
                
                LabeledContent("Status") {
                    Text(DisplayVM.hingeStatusDescription(hinge.status))
                }
            } else {
                Text(hasReceivedContext ? "Hinge unavailable" : "Waiting for hinge data")
                    .secondary()
            }
        }
        .homeCard()
        .onHingeChange { _, newContext in
            hinge = newContext.hinge
            hasReceivedContext = true
        }
    }
}
#endif
