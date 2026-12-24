import ScrechKit

struct HomeSystemCard: View {
    @Environment(SystemVM.self) private var system
    
    var body: some View {
        HomeCardLink {
            SystemSpecs()
                .environment(system)
        } label: {
            HStack(alignment: .top) {
                VStack(alignment: .leading) {
                    HomeCardHeader("System")
                    
                    Spacer(minLength: 16)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        HomeValueText(SystemVM.operatingSystem)
                        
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
