import ScrechKit

struct SpeedTestHistoryRow: View {
    private let record: SpeedTestRecord
    
    init(_ record: SpeedTestRecord) {
        self.record = record
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(record.date, format: .dateTime.day().month().hour().minute())
                .footnote()
                .secondary()
            
            speed(record.results.download, icon: "arrow.down", title: "Download", tint: .blue)
            
            speed(record.results.upload, icon: "arrow.up", title: "Upload", tint: .green)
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
            Image(systemName: icon)
                .foregroundStyle(tint)
                .bold()
                .accessibilityLabel(title)
            
            SpeedTestSpeedView(measurement?.speed)
        }
    }
}
