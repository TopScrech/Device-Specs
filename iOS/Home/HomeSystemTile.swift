#if os(iOS)
import ScrechKit

/// The system tile, shown both on the Home screen and at the top of the system specs
struct HomeSystemTile: View {
    /// Hides the name and vertically centers the version, as the page already has a title
    var isNameHidden = false
    
    var body: some View {
        HStack(alignment: .top) {
            ZStack(alignment: .topLeading) {
                VStack(alignment: .leading) {
                    HomeCardHeader("System")
                        .opacity(isNameHidden ? 0 : 1)
                    
                    Spacer(minLength: 16)
                    
                    // Reserves the space, so that the tile keeps its height when the version is centered
                    HomeSystemVersion()
                        .hidden()
                }
                
                HomeSystemVersion()
                    .frame(maxHeight: .infinity, alignment: isNameHidden ? .leading : .bottomLeading)
            }
            .frame(maxHeight: .infinity, alignment: .topLeading)
            
            Spacer(minLength: 0)
            
            HomeSystemIcon()
        }
        // Matches the corners of the list, so that they do not change once its row replaces the moving tile
        .homeCard(cornerRadius: isNameHidden ? HomeCardMetrics.listCornerRadius : HomeCardMetrics.cornerRadius)
    }
}

#Preview {
    HomeSystemTile()
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .environment(SoftwareUpdateVM())
        .darkSchemePreferred()
}
#endif
