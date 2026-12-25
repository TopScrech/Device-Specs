import SwiftUI

struct HapticButtons: View {
    private let feedbacks: [String: SensoryFeedback]
    
    init(_ feedbacks: [String: SensoryFeedback]) {
        self.feedbacks = feedbacks
    }
    
    var body: some View {
        ForEach(feedbacks.sorted { $0.key < $1.key }, id: \.key) { key, feedback in
            HapticButton(key, feedback: feedback)
        }
        
        if #available(iOS 17.5, watchOS 10.5, *) {
            HapticButton("Path complete", feedback: .pathComplete)
        }
    }
}
