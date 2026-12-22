#if os(iOS)
import SwiftUI

/// Shows the intro over the app until it is completed
struct IntroPresenter: ViewModifier {
    @Environment(NavState.self) private var nav
    @EnvironmentObject private var store: ValueStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    @State private var outroTime = 0.0
    @State private var isFinishing = false
    @State private var folds = false
    @State private var home: IntroScreenshot?
    @State private var cover: IntroScreenshot?
    
    func body(content: Content) -> some View {
        content
            .allowsHitTesting(store.introCompleted)
            .accessibilityHidden(!store.introCompleted)
            .overlay {
                if !store.introCompleted {
                    IntroView(outroTime: outroTime, folds: folds, home: home, cover: cover) { coverSize in
                        Task {
                            await finish(coverSize: coverSize)
                        }
                    }
                        .transition(.opacity)
                }
            }
            .animation(.smooth(duration: 0.6), value: store.introCompleted)
    }
    
    private func finish(coverSize: CGSize?) async {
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
        folds = coverSize != nil
        
        if let coverSize {
            cover = await IntroHomeSnapshot.capture(coverHome, size: coverSize)
        }
        
        let duration = IntroTimeline.outroDuration(folds: folds)
        
        withAnimation(.linear(duration: duration)) {
            outroTime = duration
        } completion: {
            // The Home view already fills the screen, so the intro is removed without a transition
            withTransaction(\.disablesAnimations, true) {
                store.introCompleted = true
                outroTime = 0
                folds = false
                home = nil
                cover = nil
                isFinishing = false
            }
        }
    }
    
    /// The Home view as the outer display shows it
    private var coverHome: some View {
        NavigationStack {
            HomeView(assistantRequest: 0)
        }
        .environment(nav)
        .environmentObject(store)
    }
}
#endif
