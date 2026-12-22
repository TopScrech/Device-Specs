#if os(iOS)
import CoreGraphics

/// Point on the cross-section of a bent display
struct IntroFoldPoint {
    /// Position on the unfolded device
    let x: CGFloat
    
    /// Position on the bent one
    let position: CGFloat
    
    /// Height above the still half
    let height: CGFloat
    
    /// Angle between the display and the still half
    let angle: Double
    
    func mixed(with other: IntroFoldPoint, by progress: CGFloat) -> IntroFoldPoint {
        IntroFoldPoint(
            x: x + (other.x - x) * progress,
            position: position + (other.position - position) * progress,
            height: height + (other.height - height) * progress,
            angle: angle + (other.angle - angle) * progress
        )
    }
}
#endif
