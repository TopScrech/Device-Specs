import SwiftUI

/// Crosshair with a dot that moves away from the center as the reading grows
struct SensorDotDial: View {
    @ScaledMetric private var size = 88.0
    @ScaledMetric private var dotSize = 18.0
    
    private let position: CGPoint
    private let tint: Color
    
    /// - Parameter x: Distance to the right of the center, where 1 is the edge of the dial
    /// - Parameter y: Distance above the center, where 1 is the edge of the dial
    init(x: Double, y: Double, tint: Color) {
        // Keeps the dot inside the circle without changing its direction
        let scale = max(1, hypot(x, y))
        
        position = CGPoint(x: x / scale, y: y / scale)
        self.tint = tint
    }
    
    private var travel: Double {
        (size - dotSize) / 2
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(.quaternary.opacity(0.5))
            
            Rectangle()
                .fill(.quaternary)
                .frame(width: 1)
            
            Rectangle()
                .fill(.quaternary)
                .frame(height: 1)
            
            Circle()
                .strokeBorder(.tertiary)
                .frame(width: dotSize + 8, height: dotSize + 8)
            
            Circle()
                .fill(tint)
                .frame(width: dotSize, height: dotSize)
                .offset(x: position.x * travel, y: -position.y * travel)
                .animation(.linear(duration: OrientationVM.updateInterval), value: position)
        }
        .frame(width: size, height: size)
        .clipShape(.circle)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack {
        SensorDotDial(x: 0, y: 0, tint: .green)
        
        SensorDotDial(x: 3, y: 1, tint: .orange)
    }
    .darkSchemePreferred()
}
