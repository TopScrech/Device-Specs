import SwiftUI

struct HomeRegularGrid: View {
    var body: some View {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            GridRow {
                HomeDeviceCard()
                    .gridCellColumns(4)
            }
            
            GridRow {
                VStack(spacing: 12) {
                    HomeSystemCard()
                    
                    HomeStorageCard()
                }
                .gridCellColumns(2)
                
                HomeProcessorCard()
                
                HomeMemoryCard()
            }
            
            GridRow {
                HomeViewBatteryCard()
                    .gridCellColumns(2)
                
                HomeDisplayCard()
                
                HomeNetworkCard()
            }
            
            GridRow {
                HomeCameraCard()
                
                HomeAccessibilityCard()
                
                HomeShortcutCard("Sensors", icon: "barometer", destination: .toSensors)
                
                HomeShortcutCard("Tests", icon: "testtube.2", destination: .toTests)
            }
        }
    }
}
