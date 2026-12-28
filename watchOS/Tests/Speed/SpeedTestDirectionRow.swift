import ScrechKit

/// Speed in one direction, which is live while the transfer is running
struct SpeedTestDirectionRow: View {
    private let direction: SpeedTestDirection
    private let measurement: SpeedTestMeasurement?
    private let liveHistory: [SpeedTestSample]?
    
    /// - Parameter liveHistory: Missing if this direction isn't being measured
    init(
        _ direction: SpeedTestDirection,
        measurement: SpeedTestMeasurement?,
        liveHistory: [SpeedTestSample]?
    ) {
        self.direction = direction
        self.measurement = measurement
        self.liveHistory = liveHistory
    }
    
    private var title: LocalizedStringKey {
        switch direction {
        case .download: "Download"
        case .upload: "Upload"
        }
    }
    
    private var icon: String {
        switch direction {
        case .download: "arrow.down.circle.fill"
        case .upload: "arrow.up.circle.fill"
        }
    }
    
    private var tint: Color {
        switch direction {
        case .download: .blue
        case .upload: .green
        }
    }
    
    private var speed: Double? {
        if let liveHistory {
            liveHistory.last?.speed ?? 0
        } else {
            measurement?.speed
        }
    }
    
    private var history: [SpeedTestSample] {
        liveHistory ?? measurement?.history ?? []
    }
    
    private var chartDuration: Double {
        // Finished tests take up the whole width, even if they ended early
        liveHistory == nil ? history.last?.time ?? SpeedTestVM.duration : SpeedTestVM.duration
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Label(title, systemImage: icon)
                .footnote()
                .foregroundStyle(tint)
            
            SpeedTestSpeedView(speed)
                .title2(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText(value: speed ?? 0))
                .animation(.default, value: speed)
            
            if !history.isEmpty {
                SpeedTestChart(history, duration: chartDuration, tint: tint)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
