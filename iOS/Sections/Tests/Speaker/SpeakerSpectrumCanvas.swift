import SwiftUI

/// Bars from the lowest to the highest pitch, with a peak at the one that is playing
struct SpeakerSpectrumCanvas: View, Animatable {
    /// Position of the current pitch from 0 to 1
    let progress: Double
    
    /// Height of the peak from 0 to 1
    var level: Double
    
    var animatableData: Double {
        get { level }
        set { level = newValue }
    }
    
    private let barCount = 40
    private let restingHeight = 0.04
    
    /// Part of the width taken by the slope on each side of the peak
    private let peakWidth = 0.035
    
    var body: some View {
        Canvas { context, size in
            let step = size.width / Double(barCount)
            let barWidth = step * 0.6
            
            var bars = Path()
            var playedBars = Path()
            var peak = Path()
            
            for index in 0..<barCount {
                let position = (Double(index) + 0.5) / Double(barCount)
                let distance = (position - progress) / peakWidth
                let strength = exp(-distance * distance / 2) * level
                let height = max(size.height * (restingHeight + (1 - restingHeight) * strength), barWidth)
                
                let bar = CGRect(
                    x: position * size.width - barWidth / 2,
                    y: size.height - height,
                    width: barWidth,
                    height: height
                )
                
                let cornerSize = CGSize(width: barWidth / 2, height: barWidth / 2)
                
                if strength > 0.02 {
                    peak.addRoundedRect(in: bar, cornerSize: cornerSize)
                } else if position < progress, level > 0 {
                    playedBars.addRoundedRect(in: bar, cornerSize: cornerSize)
                } else {
                    bars.addRoundedRect(in: bar, cornerSize: cornerSize)
                }
            }
            
            let shading = GraphicsContext.Shading.linearGradient(
                Gradient(colors: [.indigo, .purple, .pink, .orange]),
                startPoint: .zero,
                endPoint: CGPoint(x: size.width, y: 0)
            )
            
            context.fill(bars, with: .style(.quaternary))
            context.fill(peak, with: shading)
            
            // Pitches that have already been played in this round
            context.opacity = 0.5
            context.fill(playedBars, with: shading)
        }
    }
}
