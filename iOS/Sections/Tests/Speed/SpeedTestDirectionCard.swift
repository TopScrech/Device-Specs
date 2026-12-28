import ScrechKit

/// Speed in one direction, which is live while the transfer is running
struct SpeedTestDirectionCard: View {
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
    
    private var isActive: Bool {
        liveHistory != nil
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
        isActive ? SpeedTestVM.duration : history.last?.time ?? SpeedTestVM.duration
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                HomeCardHeader(title)
                
                Spacer()
                
                Image(systemName: icon)
                    .title2()
                    .foregroundStyle(isActive || measurement != nil ? AnyShapeStyle(tint) : AnyShapeStyle(.tertiary))
                    .symbolEffect(.pulse, isActive: isActive)
                    .accessibilityHidden(true)
            }
            
            SpeedTestSpeedView(speed)
                .largeTitle(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText(value: speed ?? 0))
                .animation(.default, value: speed)
            
            SpeedTestChart(history, duration: chartDuration, tint: tint)
            
            LabeledContent("Latency under load") {
                SpeedTestValueView(measurement?.latency, unit: "ms")
            }
            .footnote()
        }
        .homeCard()
        .accessibilityElement(children: .combine)
    }
}

#if os(iOS)
#Preview {
    VStack {
        SpeedTestDirectionCard(.download, measurement: SpeedTestResults.mock.download, liveHistory: nil)
        
        SpeedTestDirectionCard(
            .upload,
            measurement: nil,
            liveHistory: SpeedTestResults.mock.upload.map { Array($0.history.prefix(30)) }
        )
        
        SpeedTestDirectionCard(.upload, measurement: nil, liveHistory: nil)
    }
    .fixedSize(horizontal: false, vertical: true)
    .padding()
    .background(Color(.systemGroupedBackground))
    .darkSchemePreferred()
}
#endif
