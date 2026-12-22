import ScrechKit

struct VisionIntroCalloutView: View {
    let callout: VisionIntroCallout
    
    private var isBattery: Bool {
        callout.step == .battery
    }
    
    var body: some View {
        VStack(spacing: 2) {
            Text(callout.value)
                .title3(.bold)
                .foregroundStyle(isBattery ? .green : .white)
            
            Text(callout.caption)
                .caption2()
                .tracking(1.5)
                .foregroundStyle(.gray)
        }
        .lineLimit(1)
        .fixedSize()
    }
}
