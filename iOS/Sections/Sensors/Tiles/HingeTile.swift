import ScrechKit

@available(iOS 27.1, *)
struct HingeTile: View {
    @ScaledMetric private var pictureHeight = 36.0
    
    @State private var hinge: DeviceHinge?
    
    private var degrees: Double? {
        hinge?.angle.degrees
    }
    
    var body: some View {
        SensorTile("Hinge") {
            HingeShape(degrees: degrees ?? 180)
                .stroke(.orange, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
                .frame(width: pictureHeight * 2, height: pictureHeight)
                .padding(3)
                .opacity(hinge == nil ? 0.4 : 1)
                .animation(.linear(duration: 0.1), value: degrees)
                .accessibilityHidden(true)
            
            Spacer(minLength: 12)
            
            Text(degrees?.sensorValue(0, unit: "°") ?? "-")
                .title3(.bold)
            
            if let hinge {
                Text(DisplayVM.hingeStatusDescription(hinge.status))
                    .footnote()
                    .secondary()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .onHingeChange { _, context in
            hinge = context.hinge
        }
    }
}
