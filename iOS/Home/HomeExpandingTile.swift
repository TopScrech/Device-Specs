#if os(iOS) || os(tvOS)
import SwiftUI

/// Layout of the tiles that are shown both on the Home screen and at the top of their page
struct HomeExpandingTile<Details: View, Picture: View>: View {
    private let title: LocalizedStringKey
    private let isNameHidden: Bool
    private let details: Details
    private let picture: Picture
    
    /// - Parameter isNameHidden: Hides the name and vertically centers the details, as the page already has a title
    init(
        _ title: LocalizedStringKey,
        isNameHidden: Bool,
        @ViewBuilder details: () -> Details,
        @ViewBuilder picture: () -> Picture
    ) {
        self.title = title
        self.isNameHidden = isNameHidden
        self.details = details()
        self.picture = picture()
    }
    
    var body: some View {
        HStack(alignment: .top) {
            ZStack(alignment: .topLeading) {
                VStack(alignment: .leading) {
                    HomeCardHeader(title)
                        .opacity(isNameHidden ? 0 : 1)
                    
                    Spacer(minLength: 16)
                    
                    // Reserves the space, so that the tile keeps its height when the details are centered
                    details
                        .hidden()
                }
                
                details
                    .frame(maxHeight: .infinity, alignment: isNameHidden ? .leading : .bottomLeading)
            }
            .frame(maxHeight: .infinity, alignment: .topLeading)
            
            Spacer(minLength: 0)
            
            picture
        }
        // Matches the corners of the list, so that they do not change once its row replaces the moving tile
        .homeCard(cornerRadius: isNameHidden ? HomeCardMetrics.listCornerRadius : HomeCardMetrics.cornerRadius)
    }
}
#endif
