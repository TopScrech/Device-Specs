#if os(iOS)
import ScrechKit

/// The system tile, shown both on the Home screen and at the top of the system specs
struct HomeSystemTile: View {
    @Environment(SoftwareUpdateVM.self) private var softwareUpdate
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading) {
                HomeCardHeader("System")
                
                Spacer(minLength: 16)
                
                VStack(alignment: .leading, spacing: 2) {
                    SystemVersionText(SystemVM.operatingSystem, update: softwareUpdate.update?.title)
                        .title(.bold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    
                    Text("\(Text("Build")) \(SystemVM.buildNumber)")
                        .footnote()
                        .secondary()
                        .lineLimit(1)
                }
            }
            .frame(maxHeight: .infinity, alignment: .topLeading)
            
            Spacer(minLength: 0)
            
            HomeSystemIcon()
        }
        .homeCard()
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
