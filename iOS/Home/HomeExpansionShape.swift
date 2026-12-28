#if os(iOS) || os(tvOS)
import SwiftUI

/// Grows from the frame of the tile to the whole screen
nonisolated struct HomeExpansionShape: Shape {
    let source: CGRect
    
    /// Frame of the tile in the list
    let tile: CGRect
    var progress: Double
    
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }
    
    func path(in rect: CGRect) -> Path {
        var path = Path(
            roundedRect: source.interpolated(to: rect, progress: progress),
            cornerRadius: HomeCardMetrics.cornerRadius * min(1, max(0, 1 - progress)),
            style: .continuous
        )
        
        // Never cuts off the tile, which can leave the page when the list is scrolled or the spring overshoots
        path.addPath(
            Path(
                roundedRect: source.interpolated(to: tile, progress: progress),
                cornerRadius: HomeCardMetrics.cornerRadius,
                style: .continuous
            )
        )
        
        return path
    }
}
#endif
