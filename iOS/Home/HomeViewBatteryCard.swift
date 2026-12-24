import ScrechKit

struct HomeViewBatteryCard: View {
    @Environment(BatteryVM.self) private var battery
    
    private var level: Int? {
        guard let level = battery.batteryLevelNumber, level >= 0 else {
            return nil
        }
        
        return level
    }
    
    private var ringColor: Color {
        if battery.lowPowerMode {
            .yellow
        } else if let level, level <= 20 {
            .red
        } else {
            .green
        }
    }
    
    var body: some View {
        HomeCardLink {
            BatterySpecs()
                .environment(battery)
        } label: {
            HStack(spacing: 16) {
                HomeBatteryRing(level: level, color: ringColor)
                
                VStack(alignment: .leading, spacing: 4) {
                    HomeCardHeader("Battery")
                    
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
            .frame(maxHeight: .infinity)
        }
    }
}
