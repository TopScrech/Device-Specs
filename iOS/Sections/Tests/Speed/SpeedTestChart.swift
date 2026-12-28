import SwiftUI
import Charts

struct SpeedTestChart: View {
    @ScaledMetric private var height = 72.0
    
    private let samples: [SpeedTestSample]
    private let duration: Double
    private let tint: Color
    
    /// - Parameter duration: Seconds that take up the whole width
    init(_ samples: [SpeedTestSample], duration: Double, tint: Color) {
        self.samples = samples
        self.duration = duration
        self.tint = tint
    }
    
    private var peak: Double {
        samples.map(\.speed).max() ?? 0
    }
    
    private var baselineColor: Color {
#if os(watchOS)
        .gray.opacity(0.4)
#else
        Color(.separator)
#endif
    }
    
    var body: some View {
        Chart {
            RuleMark(y: .value(String("Speed"), 0))
                .foregroundStyle(baselineColor)
            
            ForEach(samples, id: \.time) {
                AreaMark(
                    x: .value(String("Time"), $0.time),
                    y: .value(String("Speed"), $0.speed)
                )
                .foregroundStyle(tint.opacity(0.2))
                
                LineMark(
                    x: .value(String("Time"), $0.time),
                    y: .value(String("Speed"), $0.speed)
                )
                .foregroundStyle(tint)
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartXScale(domain: 0...max(duration, 1))
        // Leaves space for the line at the peak
        .chartYScale(domain: 0...max(peak * 1.1, 1))
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

#Preview {
    SpeedTestChart(SpeedTestResults.mock.download?.history ?? [], duration: 6, tint: .blue)
        .padding()
        .darkSchemePreferred()
}
