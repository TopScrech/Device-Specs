import SwiftUI

struct SpeedTestHistoryView: View {
    @Environment(SpeedTestHistory.self) private var history
    
    var body: some View {
        List {
            ForEach(history.records) { record in
                NavigationLink {
                    SpeedTestResultsView(
                        record.results,
                        connection: record.results.connection,
                        provider: record.results.provider ?? .cloudflare
                    )
                    .navigationTitle(Text(record.date, format: .dateTime.day().month().hour().minute()))
                } label: {
                    SpeedTestHistoryRow(record)
                }
            }
        }
        .navigationTitle("History")
        .overlay {
            if history.records.isEmpty {
                ContentUnavailableView("No tests yet", systemImage: "clock.arrow.circlepath")
            }
        }
    }
}

#Preview {
    NavigationStack {
        SpeedTestHistoryView()
    }
    .environment(SpeedTestHistory.mock)
    .darkSchemePreferred()
}
