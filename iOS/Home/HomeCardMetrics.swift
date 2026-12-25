nonisolated enum HomeCardMetrics {
    static let cornerRadius = 22.0
    
    /// Radius to which an inset grouped list clips its rows, when it is larger than the one of the cards
    static var listCornerRadius: Double {
        if #available(iOS 26, *) {
            26
        } else {
            cornerRadius
        }
    }
}
