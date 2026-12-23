import ScrechKit

struct VisionIntroCalloutView: View {
    let vm: VisionIntroVM
    let step: VisionIntroStep
    
    var body: some View {
        // Read here, so the battery level stays up to date
        let callout = vm.callout(for: step)
        
        VStack(spacing: 2) {
            Text(callout?.value ?? "-")
                .title3(.bold)
                .foregroundStyle(step == .battery ? .green : .white)
            
            Text(step.category.uppercased())
                .caption2()
                .tracking(1.5)
                .foregroundStyle(.gray)
        }
        .lineLimit(1)
        .fixedSize()
    }
}
