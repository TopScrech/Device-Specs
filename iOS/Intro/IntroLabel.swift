#if os(iOS)
import CoreGraphics

/// Placement of a callout around the drawing
struct IntroLabel {
    let anchor: IntroAnchor
    let side: IntroSide
    
    /// Distance from the top of its layer, stretches with the height of the drawing
    let offset: CGFloat
}
#endif
