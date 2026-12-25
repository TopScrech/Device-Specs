#if os(iOS)
import ScrechKit

/// The system tile, shown both on the Home screen and at the top of the system specs
struct HomeSystemTile: View {
    var isNameHidden = false
    
    var body: some View {
        HomeExpandingTile("System", isNameHidden: isNameHidden) {
            HomeSystemVersion()
        } picture: {
            HomeSystemIcon()
        }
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
