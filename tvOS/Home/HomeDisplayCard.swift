import SwiftUI

struct HomeDisplayCard: View {
    @Environment(DisplayVM.self) private var display
    
    /// Without spaces, so that the whole resolution is shown in one size
    private var resolution: String {
        DisplayVM.resolution.replacing(" x ", with: "×")
    }
    
    var body: some View {
        HomeViewCard("Display", value: resolution, detail: Text(verbatim: "\(DisplayVM.refreshRate) Hz")) {
            DisplaySpecs()
                .environment(display)
        }
    }
}
