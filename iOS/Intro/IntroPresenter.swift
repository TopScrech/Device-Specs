#if os(iOS)
import SwiftUI

/// Shows the intro over the app until it is completed
struct IntroPresenter: ViewModifier {
    @Environment(NavState.self) private var nav
    @EnvironmentObject private var store: ValueStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @State private var outroTime = 0.0
    @State private var isFinishing = false
    @State private var home: IntroHomeSnapshot?
    
    func body(content: Content) -> some View {
        content
            .allowsHitTesting(store.introCompleted)
            .accessibilityHidden(!store.introCompleted)
            .overlay {
                if !store.introCompleted {
                    IntroView(outroTime: outroTime, home: home) {
                        Task {
                            await finish()
                        }
                    }
                        .transition(.opacity)
                }
            }
            .animation(.smooth(duration: 0.6), value: store.introCompleted)
    }
    
    private func finish() async {
        guard !isFinishing else {
            return
        }
        
        isFinishing = true
        
        // Replaying from the debug settings should still end on the Home view
        if !nav.path.isEmpty {
            withTransaction(\.disablesAnimations, true) {
                nav.path = .init()
            }
            
            // Gives the Home view time to appear before it is captured
            try? await Task.sleep(for: .seconds(0.15))
        }
        
        guard !reduceMotion else {
            store.introCompleted = true
            isFinishing = false
            return
        }
        
        home = IntroHomeSnapshot.capture()
        
        withAnimation(.linear(duration: IntroTimeline.outroDuration)) {
            outroTime = IntroTimeline.outroDuration
        } completion: {
            // The Home view already fills the screen, so the intro is removed without a transition
            withTransaction(\.disablesAnimations, true) {
                store.introCompleted = true
                outroTime = 0
                home = nil
                isFinishing = false
            }
        }
    }
}
#endif
