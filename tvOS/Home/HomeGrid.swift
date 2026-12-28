import SwiftUI

struct HomeGrid: View {
    private let spacing = HomeCardMetrics.spacing
    
    var body: some View {
        Grid(horizontalSpacing: spacing, verticalSpacing: spacing) {
            GridRow {
                HomeDeviceCard()
                    .gridCellColumns(2)
                
                HomeSystemCard()
                    .gridCellColumns(2)
            }
            
            GridRow {
                HomeProcessorCard()
                
                HomeMemoryCard()
                
                VStack(spacing: spacing) {
                    HomeStorageCard()
                    
                    HStack(spacing: spacing) {
                        HomeDisplayCard()
                        
                        HomeNetworkCard()
                    }
                }
                .gridCellColumns(2)
            }
            
            GridRow {
                HomeAccessibilityCard()
                
                HomeSensorsCard()
                
                HomeTestsCard()
                
                HomeSettingsCard()
            }
        }
    }
}
