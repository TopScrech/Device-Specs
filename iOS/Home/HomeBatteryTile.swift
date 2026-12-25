#if os(iOS)
import SwiftUI

/// The battery tile, shown both on the Home screen and at the top of the battery specs
struct HomeBatteryTile: View {
    @Environment(BatteryVM.self) private var battery
    
    /// Hides the name and vertically centers the status, as the page already has a title
    var isNameHidden = false
    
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
        HStack(spacing: 16) {
            HomeBatteryRing(level: level, color: ringColor)
            
            ZStack(alignment: isNameHidden ? .leading : .bottomLeading) {
                // Reserves the space, so that the tile keeps its height when the status is centered
                VStack(alignment: .leading, spacing: 4) {
                    HomeCardHeader("Battery")
                        .opacity(isNameHidden ? 0 : 1)
                    
                    HomeBatteryStatus()
                        .hidden()
                }
                
                HomeBatteryStatus()
            }
        }
        .frame(maxHeight: .infinity)
        // Matches the corners of the list, so that they do not change once its row replaces the moving tile
        .homeCard(cornerRadius: isNameHidden ? HomeCardMetrics.listCornerRadius : HomeCardMetrics.cornerRadius)
    }
}

#Preview {
    HomeBatteryTile()
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .environment(BatteryVM())
        .darkSchemePreferred()
}
#endif
