import CoreGraphics

nonisolated extension CGRect {
    /// A spring can take the progress outside of 0...1, which only affects the vertical axis
    /// so that the width never goes past the margins
    func interpolated(to target: CGRect, progress: Double) -> CGRect {
        let horizontalProgress = min(1, max(0, progress))
        
        return CGRect(
            x: minX + (target.minX - minX) * horizontalProgress,
            y: minY + (target.minY - minY) * progress,
            width: width + (target.width - width) * horizontalProgress,
            height: height + (target.height - height) * progress
        )
    }
}
