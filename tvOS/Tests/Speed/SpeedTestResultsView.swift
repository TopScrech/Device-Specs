import SwiftUI

/// Results of a running or finished test, which fit on the TV without scrolling
struct SpeedTestResultsView: View {
    private let results: SpeedTestResults
    private let connection: SpeedTestConnection?
    private let provider: SpeedTestProvider
    private let phase: SpeedTestPhase
    private let currentHistory: [SpeedTestSample]
    
    private let spacing = HomeCardMetrics.spacing
    
    /// - Parameter currentHistory: Speed of the running transfer over time
    init(
        _ results: SpeedTestResults,
        connection: SpeedTestConnection?,
        provider: SpeedTestProvider,
        phase: SpeedTestPhase = .idle,
        currentHistory: [SpeedTestSample] = []
    ) {
        self.results = results
        self.connection = connection
        self.provider = provider
        self.phase = phase
        self.currentHistory = currentHistory
    }
    
    var body: some View {
        VStack(spacing: spacing) {
            SpeedTestRouteCard(
                connection: connection,
                provider: provider,
                server: results.server,
                latency: results.latency?.median,
                isMeasuringLatency: phase == .latency
            )
            .homeFocusSurface(false)
            
            HStack(spacing: spacing) {
                SpeedTestDirectionCard(
                    .download,
                    measurement: results.download,
                    liveHistory: phase == .download ? currentHistory : nil
                )
                .homeFocusSurface(false)
                
                SpeedTestDirectionCard(
                    .upload,
                    measurement: results.upload,
                    liveHistory: phase == .upload ? currentHistory : nil
                )
                .homeFocusSurface(false)
            }
            
            HStack(spacing: spacing) {
                SpeedTestTile("Jitter") {
                    if phase == .latency {
                        ProgressView()
                    } else {
                        SpeedTestValueView(results.latency?.jitter, unit: "ms")
                    }
                }
                .homeFocusSurface(false)
                
                SpeedTestTile("Data used") {
                    if results.dataUsed > 0 {
                        Text(results.dataUsed, format: .byteCount(style: .decimal))
                    } else {
                        Text(verbatim: "-")
                    }
                }
                .homeFocusSurface(false)
            }
        }
        // The cards would otherwise stretch to the height of the screen
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    SpeedTestResultsView(.mock, connection: SpeedTestResults.mock.connection, provider: .cloudflare)
        .darkSchemePreferred()
}
