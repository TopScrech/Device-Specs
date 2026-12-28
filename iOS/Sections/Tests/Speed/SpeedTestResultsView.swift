import SwiftUI

/// Results of a running or finished test
struct SpeedTestResultsView: View {
    private let results: SpeedTestResults
    private let connection: SpeedTestConnection?
    private let provider: SpeedTestProvider
    private let phase: SpeedTestPhase
    private let currentHistory: [SpeedTestSample]
    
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
        ScrollView {
            VStack(spacing: 12) {
                SpeedTestRouteCard(
                    connection: connection,
                    provider: provider,
                    server: results.server,
                    latency: results.latency?.median,
                    isMeasuringLatency: phase == .latency
                )
                
                SpeedTestDirectionCard(
                    .download,
                    measurement: results.download,
                    liveHistory: phase == .download ? currentHistory : nil
                )
                
                SpeedTestDirectionCard(
                    .upload,
                    measurement: results.upload,
                    liveHistory: phase == .upload ? currentHistory : nil
                )
                
                HStack(spacing: 12) {
                    SpeedTestTile("Jitter") {
                        if phase == .latency {
                            ProgressView()
                        } else {
                            SpeedTestValueView(results.latency?.jitter, unit: "ms")
                        }
                    }
                    
                    SpeedTestTile("Data used") {
                        if results.dataUsed > 0 {
                            Text(results.dataUsed, format: .byteCount(style: .decimal))
                        } else {
                            Text(verbatim: "-")
                        }
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
#if !os(visionOS)
        .background(Color(.systemGroupedBackground))
#endif
        .scrollIndicators(.never)
    }
}

#Preview {
    SpeedTestResultsView(.mock, connection: SpeedTestResults.mock.connection, provider: .cloudflare)
        .darkSchemePreferred()
}
