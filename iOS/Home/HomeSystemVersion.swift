#if os(iOS) || os(tvOS)
import ScrechKit

struct HomeSystemVersion: View {
    @Environment(SoftwareUpdateVM.self) private var softwareUpdate
    
    var body: some View {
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
}

#Preview {
    HomeSystemVersion()
        .environment(SoftwareUpdateVM())
        .darkSchemePreferred()
}
#endif
