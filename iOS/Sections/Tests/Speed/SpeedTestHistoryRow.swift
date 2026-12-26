import ScrechKit

struct SpeedTestHistoryRow: View {
    private let record: SpeedTestRecord
    
    init(_ record: SpeedTestRecord) {
        self.record = record
    }
    
    private var connection: SpeedTestConnection? {
        record.results.connection
    }
    
    var body: some View {
        HStack {
            SpeedTestRouteIcon(connection?.type.icon ?? "network", isActive: connection != nil)
            
            VStack(alignment: .leading) {
                (connection?.name.map { Text($0) } ?? connection?.type.title ?? Text("Network"))
                    .headline()
                
                Text(record.date, format: .dateTime.day().month().hour().minute())
                    .footnote()
                    .secondary()
            }
            .lineLimit(1)
            
            Spacer()
            
            VStack(alignment: .trailing) {
                speed(record.results.download, icon: "arrow.down", title: "Download", tint: .blue)
                
                speed(record.results.upload, icon: "arrow.up", title: "Upload", tint: .green)
            }
            .subheadline()
            .fixedSize()
        }
        .accessibilityElement(children: .combine)
    }
    
    private func speed(
        _ measurement: SpeedTestMeasurement?,
        icon: String,
        title: LocalizedStringKey,
        tint: Color
    ) -> some View {
        HStack {
            SpeedTestSpeedView(measurement?.speed)
            
            Image(systemName: icon)
                .foregroundStyle(tint)
                .bold()
                .accessibilityLabel(title)
        }
    }
}
