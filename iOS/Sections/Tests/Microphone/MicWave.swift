import SwiftUI

struct MicWave {
    let color: Color
    let cycles: Double
    let speed: Double
    let height: Double
    
    func line(in size: CGSize, time: Double, level: Double) -> Path {
        Path {
            $0.addLines(points(in: size, time: time, level: level))
        }
    }
    
    /// Area between the line and its delayed, lower copy
    func ribbon(in size: CGSize, time: Double, level: Double) -> Path {
        Path {
            $0.addLines(points(in: size, time: time, level: level))
            
            for point in points(in: size, time: time, level: level, delay: 1.2, scale: 0.4).reversed() {
                $0.addLine(to: point)
            }
            
            $0.closeSubpath()
        }
    }
    
    private func points(
        in size: CGSize,
        time: Double,
        level: Double,
        delay: Double = 0,
        scale: Double = 1
    ) -> [CGPoint] {
        let steps = 90
        
        // Keeps breathing when it's silent
        let amplitude = size.height / 2 * 0.9 * height * scale * (0.06 + 0.94 * level)
        
        return (0...steps).map { step in
            let progress = Double(step) / Double(steps)
            let offset = 2 * progress - 1
            
            // Flattens the wave towards the edges
            let envelope = pow(1 - offset * offset, 2)
            let angle = progress * cycles * 2 * .pi + time * speed - delay
            
            return CGPoint(
                x: progress * size.width,
                y: size.height / 2 + sin(angle) * envelope * amplitude
            )
        }
    }
}
