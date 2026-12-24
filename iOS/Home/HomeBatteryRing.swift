import ScrechKit

struct HomeBatteryRing: View {
    private let level: Int?
    private let color: Color
    
    init(level: Int?, color: Color) {
        self.level = level
        self.color = color
    }
    
    @ScaledMetric private var size = 88.0
    @ScaledMetric private var lineWidth = 10.0
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.2), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0, to: Double(level ?? 0) / 100)
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            
            Group {
                if let level {
                    Text(Double(level) / 100, format: .percent.precision(.fractionLength(0)))
                } else {
                    Text("N/a")
                }
            }
            .title3(.bold)
            .foregroundStyle(level == nil ? .secondary : color)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .padding(lineWidth)
            .contentTransition(.numericText())
        }
        .frame(width: size, height: size)
        .padding(lineWidth / 2)
        .animation(.smooth, value: level)
    }
}

#Preview {
    HStack {
        HomeBatteryRing(level: 15, color: .red)
        
        HomeBatteryRing(level: 80, color: .green)
        
        HomeBatteryRing(level: nil, color: .green)
    }
    .darkSchemePreferred()
}
