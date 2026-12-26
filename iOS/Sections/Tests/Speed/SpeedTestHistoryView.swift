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
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    SpeedTestHistoryRow(record)
                }
            }
            .onDelete(perform: history.delete)
        }
        .navigationTitle("History")
        .scrollIndicators(.never)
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
