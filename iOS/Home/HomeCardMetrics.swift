nonisolated enum HomeCardMetrics {
#if os(tvOS)
    static let cornerRadius = 44.0
    static let padding = 32.0
    static let spacing = 40.0
    static let focusScale = 1.04
#else
    static let cornerRadius = 22.0
#endif
    
    /// Radius to which an inset grouped list clips its rows, when it is larger than the one of the cards
    static var listCornerRadius: Double {
        if #available(iOS 26, *) {
            26
        } else {
            cornerRadius
        }
    }
}
