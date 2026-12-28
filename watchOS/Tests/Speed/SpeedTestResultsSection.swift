import SwiftUI

/// Results of a running or finished test
struct SpeedTestResultsSection: View {
    let results: SpeedTestResults
    let connection: SpeedTestConnection?
    var phase = SpeedTestPhase.idle
    
    /// Speed of the running transfer over time
    var currentHistory: [SpeedTestSample] = []
    
    var body: some View {
        Section {
            SpeedTestDirectionRow(
                .download,
                measurement: results.download,
                liveHistory: phase == .download ? currentHistory : nil
            )
            
            SpeedTestDirectionRow(
                .upload,
                measurement: results.upload,
                liveHistory: phase == .upload ? currentHistory : nil
            )
            
            LabeledContent("Latency") {
                if phase == .latency {
                    ProgressView()
                } else {
                    SpeedTestValueView(results.latency?.median, unit: "ms")
                }
            }
            
            LabeledContent("Jitter") {
                SpeedTestValueView(results.latency?.jitter, unit: "ms")
            }
            
            if results.dataUsed > 0 {
                LabeledContent("Data used") {
                    Text(results.dataUsed, format: .byteCount(style: .decimal))
                        .monospacedDigit()
                }
            }
            
            // Missing while the watch is online through the iPhone
            if let connection {
                LabeledContent("Network") {
                    connection.name.map { Text(verbatim: $0) } ?? connection.type.title
                }
            }
            
            if let server = results.server {
                LabeledContent("Server", value: server)
            }
        }
    }
}
