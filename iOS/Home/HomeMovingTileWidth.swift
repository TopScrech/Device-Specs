#if os(iOS) || os(tvOS)
import SwiftUI

/// Changes the width of the moving tile without the bounce of the spring, so that it never goes past the margins
struct HomeMovingTileWidth: ViewModifier, @MainActor Animatable {
    let source: CGRect
    let target: CGRect
    var progress: Double
    
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }
    
    func body(content: Content) -> some View {
        let frame = source.interpolated(to: target, progress: progress)
        
        content
            .frame(width: frame.width)
            .offset(x: frame.midX)
    }
}
#endif
