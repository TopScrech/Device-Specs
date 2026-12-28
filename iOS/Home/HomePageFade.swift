#if os(iOS) || os(tvOS)
import SwiftUI

/// Shows the page only once the tile has come close to its place in the list
struct HomePageFade: ViewModifier, @MainActor Animatable {
    var progress: Double
    
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }
    
    func body(content: Content) -> some View {
        content
            .opacity(min(1, max(0, (progress - 0.5) * 2)))
    }
}
#endif
