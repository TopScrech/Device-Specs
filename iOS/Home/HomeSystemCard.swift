import ScrechKit

struct HomeSystemCard: View {
    @Environment(SystemVM.self) private var system
    @Environment(SoftwareUpdateVM.self) private var softwareUpdate
    
    var body: some View {
        HomeCardLink {
            SystemSpecs()
                .environment(system)
                .environment(softwareUpdate)
        } label: {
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
        }
    }
}
