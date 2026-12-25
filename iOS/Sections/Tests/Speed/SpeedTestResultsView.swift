import SwiftUI

struct SpeedTestResultsView: View {
    private let results: SpeedTestResults
    
    init(_ results: SpeedTestResults) {
        self.results = results
    }
    
    var body: some View {
        Section {
            LabeledContent("Latency") {
                SpeedTestValueView(results.latency?.median, unit: "ms")
            }
            
            LabeledContent("Jitter") {
                SpeedTestValueView(results.latency?.jitter, unit: "ms")
            }
        }
        
        Section("Download") {
            SpeedTestMeasurementView(results.download)
        }
        
        Section("Upload") {
            SpeedTestMeasurementView(results.upload)
        }
        
        Section {
            LabeledContent("Server", value: results.server ?? "-")
            
            LabeledContent("Data used", value: results.dataUsed, format: .byteCount(style: .decimal))
                .monospacedDigit()
        }
    }
}

#Preview {
    List {
        SpeedTestResultsView(
            SpeedTestResults(
                latency: LatencyStats([12, 14, 11, 12]),
                download: SpeedTestMeasurement(speed: 427.9, latency: 38),
                server: "Amsterdam (AMS)",
                dataUsed: 412_000_000
            )
        )
    }
    .darkSchemePreferred()
}
