import SwiftUI

/// Shows the intro over the app until it is completed
struct VisionIntroPresenter: ViewModifier {
    @ObservedObject private var store = ValueStore.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    func body(content: Content) -> some View {
        content
            .allowsHitTesting(store.introCompleted)
            .accessibilityHidden(!store.introCompleted)
            .overlay {
                if !store.introCompleted {
                    VisionIntroView {
                        // The Home view is already uncovered, so the intro only fades with Reduce Motion
                        withAnimation(reduceMotion ? .smooth(duration: 0.6) : nil) {
                            store.introCompleted = true
                        }
                    }
                    .transition(.opacity)
                }
            }
    }
}
