import SwiftUI

/// Look of the chip tile, picked from the chip name
enum HomeChipStyle {
    case regular, pro, mSeries
    
    init(family: String, tier: String?) {
        // Checked first so that chips such as "M4 Pro" stay in the M series
        if family.hasPrefix("M") {
            self = .mSeries
        } else if tier == "Pro" {
            self = .pro
        } else {
            self = .regular
        }
    }
    
    var fill: LinearGradient {
        switch self {
        case .regular:
            LinearGradient(colors: [Color(white: 0.12), Color(white: 0.02)], startPoint: .top, endPoint: .bottom)
            
        case .pro, .mSeries:
            LinearGradient(colors: [Color(white: 0.024)], startPoint: .top, endPoint: .bottom)
        }
    }
    
    var rim: LinearGradient {
        switch self {
        case .regular:
            LinearGradient(
                stops: [
                    .init(color: .white.opacity(0.75), location: 0),
                    .init(color: .white.opacity(0.2), location: 0.35),
                    .init(color: .white.opacity(0.25), location: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            
        case .pro:
            LinearGradient(
                colors: [
                    Color(red: 1, green: 0.82, blue: 0.48),
                    Color(red: 1, green: 0.48, blue: 0.18),
                    Color(red: 0.72, green: 0.2, blue: 0.11)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
        case .mSeries:
            LinearGradient(
                stops: [
                    .init(color: Color(red: 1, green: 0.7, blue: 0.25), location: 0),
                    .init(color: Color(red: 1, green: 0.31, blue: 0.43), location: 0.35),
                    .init(color: Color(red: 0.71, green: 0.36, blue: 1), location: 0.65),
                    .init(color: Color(red: 0.25, green: 0.55, blue: 1), location: 1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
    
    var tierColor: Color {
        switch self {
        case .regular: Color(white: 0.56)
        case .pro: Color(red: 1, green: 0.6, blue: 0.3)
        case .mSeries: .white
        }
    }
    
    var hasGlow: Bool {
        self != .regular
    }
}
