#if os(iOS)
import SwiftUI

/// iPhone 18 Pro Max line art in phone units: x is 0...1 across the width, y is 0...height along the length
enum IntroBlueprint {
    nonisolated static let height = 2.1
    nonisolated static let screenInset = 0.03
    
    /// Corner of the display while the whole phone is visible
    static let screenCorner = 0.125
    
    // Display
    static let island = rounded(0.37, 0.075, 0.26, 0.075, corner: 0.0375)
    
    // Logic board: a strip along the top with a leg running down beside the battery
    static let board = polygon([
        CGPoint(x: 0.05, y: 0.06), CGPoint(x: 0.95, y: 0.06), CGPoint(x: 0.95, y: 1.27),
        CGPoint(x: 0.69, y: 1.27), CGPoint(x: 0.69, y: 0.5), CGPoint(x: 0.05, y: 0.5)
    ], corner: 0.035)
    
    static let storage = rounded(0.1, 0.15, 0.18, 0.26, corner: 0.015)
    static let processor = rounded(0.35, 0.13, 0.29, 0.29, corner: 0.02)
    static let processorLid = rounded(0.395, 0.175, 0.2, 0.2, corner: 0.015)
    static let memory = rounded(0.72, 0.15, 0.18, 0.24, corner: 0.015)
    static let modem = rounded(0.735, 0.56, 0.17, 0.2, corner: 0.012)
    static let shield = rounded(0.735, 0.9, 0.17, 0.3, corner: 0.02)
    
    static let passives: [Path] = [
        (0.31, 0.16), (0.31, 0.22), (0.31, 0.28), (0.31, 0.34),
        (0.67, 0.16), (0.67, 0.22), (0.67, 0.28), (0.67, 0.34),
        (0.74, 0.45), (0.8, 0.45), (0.86, 0.45),
        (0.75, 0.82), (0.81, 0.82), (0.87, 0.82)
    ].map {
        rounded($0.0 - 0.012, $0.1, 0.024, 0.036, corner: 0.004)
    }
    
    // Battery wraps around the leg of the logic board
    static let batteryTop: CGFloat = 0.56
    static let batteryBottom: CGFloat = 2.04
    
    static let battery = polygon([
        CGPoint(x: 0.05, y: batteryTop), CGPoint(x: 0.63, y: batteryTop), CGPoint(x: 0.63, y: 1.34),
        CGPoint(x: 0.95, y: 1.34), CGPoint(x: 0.95, y: batteryBottom), CGPoint(x: 0.05, y: batteryBottom)
    ], corner: 0.06)
    
    static let batteryCell = polygon([
        CGPoint(x: 0.085, y: batteryTop + 0.035), CGPoint(x: 0.595, y: batteryTop + 0.035), CGPoint(x: 0.595, y: 1.375),
        CGPoint(x: 0.915, y: 1.375), CGPoint(x: 0.915, y: batteryBottom - 0.035), CGPoint(x: 0.085, y: batteryBottom - 0.035)
    ], corner: 0.035)
    
    // Back housing
    static let housingDepth = 0.07
    static let cavity = rounded(0.035, 0.035, 0.93, height - 0.07, corner: 0.125)
    static let buttonElevation: ClosedRange<CGFloat> = -0.052 ... -0.018
    
    static func buttons(on side: IntroButtonSide) -> [Path] {
        switch side {
        case .power: [
            button(x: -0.014, y: 0.56, width: 0.014, length: 0.26),
            button(x: -0.009, y: 1.18, width: 0.009, length: 0.21)
        ]
            
        case .volume: [
            button(x: 1, y: 0.39, width: 0.014, length: 0.1),
            button(x: 1, y: 0.56, width: 0.014, length: 0.16),
            button(x: 1, y: 0.77, width: 0.014, length: 0.16)
        ]
        }
    }
    
    static let plateau = rounded(0.04, 0.04, 0.92, 0.55, corner: 0.13)
    static let backGlass = rounded(0.09, 0.68, 0.82, 1.33, corner: 0.09)
    static let magSafeCenter = CGPoint(x: 0.5, y: 1.3)
    static let magSafeRadius: CGFloat = 0.26
    static let magSafe = circle(magSafeCenter, magSafeRadius)
    
    /// Ordered back to front, so nearer lenses cover the ones behind them
    static let lensCenters = [CGPoint(x: 0.225, y: 0.205), CGPoint(x: 0.46, y: 0.32), CGPoint(x: 0.225, y: 0.435)]
    static let lensRadius: CGFloat = 0.102
    static let flash = circle(CGPoint(x: 0.81, y: 0.17), 0.042)
    static let microphone = circle(CGPoint(x: 0.81, y: 0.315), 0.013)
    static let lidar = circle(CGPoint(x: 0.81, y: 0.46), 0.042)
    
    /// Follows the corners of the display, so the frame around it stays even
    static func body(screenCorner: CGFloat) -> Path {
        rounded(0, 0, 1, height, corner: screenCorner + 0.025)
    }
    
    static func screen(corner: CGFloat) -> Path {
        rounded(
            screenInset,
            screenInset,
            1 - screenInset * 2,
            height - screenInset * 2,
            corner: corner
        )
    }
    
    static func batteryCharge(_ level: Double) -> Path {
        let fillHeight = (batteryBottom - batteryTop) * min(max(level, 0), 1)
        
        return Path(CGRect(x: 0, y: batteryBottom - fillHeight, width: 1, height: fillHeight))
    }
    
    static func circle(_ center: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
    
    private static func button(x: CGFloat, y: CGFloat, width: CGFloat, length: CGFloat) -> Path {
        rounded(x, y, width, length, corner: width / 2)
    }
    
    private static func rounded(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, corner: CGFloat) -> Path {
        Path(roundedRect: CGRect(x: x, y: y, width: width, height: height), cornerRadius: corner, style: .continuous)
    }
    
    private static func polygon(_ points: [CGPoint], corner: CGFloat) -> Path {
        var path = Path()
        
        guard let first = points.first, let last = points.last else {
            return path
        }
        
        path.move(to: CGPoint(x: (first.x + last.x) / 2, y: (first.y + last.y) / 2))
        
        for (index, point) in points.enumerated() {
            path.addArc(tangent1End: point, tangent2End: points[(index + 1) % points.count], radius: corner)
        }
        
        path.closeSubpath()
        
        return path
    }
}
#endif
