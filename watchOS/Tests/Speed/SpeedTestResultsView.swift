import ScrechKit

/// Saved test, opened from the history
struct SpeedTestResultsView: View {
    private let results: SpeedTestResults
    private let connection: SpeedTestConnection?
    private let provider: SpeedTestProvider
    
    init(_ results: SpeedTestResults, connection: SpeedTestConnection?, provider: SpeedTestProvider) {
        self.results = results
        self.connection = connection
        self.provider = provider
    }
    
    var body: some View {
        List {
            SpeedTestResultsSection(results: results, connection: connection)
            
            Text(verbatim: provider.title)
                .footnote()
                .secondary()
        }
    }
}

#Preview {
    SpeedTestResultsView(.mock, connection: SpeedTestResults.mock.connection, provider: .cloudflare)
        .darkSchemePreferred()
}
