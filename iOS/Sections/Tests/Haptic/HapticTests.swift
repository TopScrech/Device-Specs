import ScrechKit

struct HapticTests: View {
    private let feedbacks: [String: SensoryFeedback] = [
        "Alignment": .alignment,
        "Increase": .increase,
        "Decrease": .decrease,
        "Success": .success,
        "Warning": .warning,
        "Error": .error,
        "Start": .start,
        "Stop": .stop,
        "Level change": .levelChange,
        "Selection": .selection,
        "Impact": .impact,
        "Impact (rigid)": .impact(flexibility: .rigid),
        "Impact (soft)": .impact(flexibility: .soft),
        "Impact (solid)": .impact(flexibility: .solid)
    ]
    
    var body: some View {
        Group {
#if os(iOS)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    TestGrid {
                        HapticButtons(feedbacks)
                    }
                    
                    Text("Not all platforms will play feedback in response to certain types")
                        .footnote()
                        .secondary()
                        .padding(.horizontal)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .background(Color(.systemGroupedBackground))
#else
            List {
                Section {
                    HapticButtons(feedbacks)
                } footer: {
                    Text("Not all platforms will play feedback in response to certain types")
                }
            }
#endif
        }
        .navigationTitle("Haptic Feedback")
        .scrollIndicators(.never)
    }
}

#Preview {
    NavigationStack {
        HapticTests()
    }
    .darkSchemePreferred()
}
