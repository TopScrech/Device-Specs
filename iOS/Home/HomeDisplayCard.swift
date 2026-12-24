import SwiftUI

struct HomeDisplayCard: View {
    @Environment(DisplayVM.self) private var display
    
    var body: some View {
        HomeViewCard("Display", value: DisplayVM.diagonalSize, detail: Text(verbatim: "\(DisplayVM.refreshRate) Hz")) {
            DisplaySpecs()
                .environment(display)
        }
    }
}
