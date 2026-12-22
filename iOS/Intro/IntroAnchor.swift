#if os(iOS)
import CoreGraphics

/// Start of a leader line
struct IntroAnchor {
    let point: CGPoint
    let elevation: CGFloat
    var leaf = IntroLeafSide.whole
}
#endif
