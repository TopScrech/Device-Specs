import SwiftUI

struct MicWaveCanvas: View, Animatable {
    @Environment(\.colorScheme) private var colorScheme
    
    let time: Double
    var level: Double
    
    var animatableData: Double {
        get { level }
        set { level = newValue }
    }
    
    private let waves = [
        MicWave(color: .indigo, cycles: 1.1, speed: 1.3, height: 1),
        MicWave(color: .purple, cycles: 1.6, speed: -1.8, height: 0.8),
        MicWave(color: .pink, cycles: 2.1, speed: 2.4, height: 0.65),
        MicWave(color: .cyan, cycles: 2.7, speed: -3.1, height: 0.5)
    ]
    
    var body: some View {
        Canvas { context, size in
            // Overlapping colors glow in the dark, but would turn white on a light background
            context.blendMode = colorScheme == .dark ? .plusLighter : .normal
            
            context.drawLayer { glow in
                glow.addFilter(.blur(radius: 18))
                glow.opacity = 0.3 + 0.5 * level
                draw(in: glow, size: size)
            }
            
            draw(in: context, size: size)
        }
    }
    
    private func draw(in context: GraphicsContext, size: CGSize) {
        for wave in waves {
            let shading = GraphicsContext.Shading.linearGradient(
                Gradient(colors: [wave.color.opacity(0), wave.color, wave.color.opacity(0)]),
                startPoint: .zero,
                endPoint: CGPoint(x: size.width, y: 0)
            )
            
            var ribbon = context
            ribbon.opacity *= 0.35
            ribbon.fill(wave.ribbon(in: size, time: time, level: level), with: shading)
            
            context.stroke(wave.line(in: size, time: time, level: level), with: shading, lineWidth: 2)
        }
    }
}
