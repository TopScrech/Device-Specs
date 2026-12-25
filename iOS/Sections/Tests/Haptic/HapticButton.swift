import ScrechKit

struct HapticButton: View {
    private let name: String
    private let feedback: SensoryFeedback
    
    init(_ name: String, feedback: SensoryFeedback) {
        self.name = name
        self.feedback = feedback
    }
    
    @State private var trigger = false
    
    var body: some View {
        Button {
            trigger.toggle()
        } label: {
#if os(iOS)
            Text(name)
                .headline()
                .multilineTextAlignment(.leading)
                .homeCard()
#else
            Text(name)
#endif
        }
        .sensoryFeedback(feedback, trigger: trigger)
#if os(iOS)
        .buttonStyle(.plain)
#else
        .foregroundStyle(.foreground)
#endif
    }
}
