import SwiftUI

struct HomeCompactGrid: View {
    var body: some View {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            GridRow {
                HomeDeviceCard()
                    .gridCellColumns(2)
            }
            
            GridRow {
                HomeProcessorCard()
                
                HomeMemoryCard()
            }
            
            GridRow {
                HomeSystemCard()
                    .gridCellColumns(2)
            }
            
            GridRow {
                HomeStorageCard()
                    .gridCellColumns(2)
            }
            
            GridRow {
                HomeViewBatteryCard()
                    .gridCellColumns(2)
            }
            
            GridRow {
                HomeDisplayCard()
                
                HomeNetworkCard()
            }
            
            GridRow {
                HomeCameraCard()
                
                HomeAccessibilityCard()
            }
            
            GridRow {
                HomeShortcutCard("Sensors", icon: "barometer", destination: .toSensors)
                
                HomeShortcutCard("Tests", icon: "testtube.2", destination: .toTests)
            }
        }
    }
}
