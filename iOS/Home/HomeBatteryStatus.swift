#if os(iOS)
import ScrechKit

struct HomeBatteryStatus: View {
    @Environment(BatteryVM.self) private var battery
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(LocalizedStringKey(battery.batteryState))
                .title2(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            
            if battery.lowPowerMode {
                Text("Low Power Mode")
                    .footnote()
                    .foregroundStyle(.yellow)
            }
        }
    }
}

#Preview {
    HomeBatteryStatus()
        .environment(BatteryVM())
        .darkSchemePreferred()
}
#endif
