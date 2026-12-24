import ScrechKit

struct HomeProcessorCard: View {
    @Environment(ProcessorVM.self) private var processor
    
    var body: some View {
        HomeCardLink {
            ProcessorSpecs()
                .environment(processor)
        } label: {
            VStack(alignment: .leading) {
                HomeCardHeader("Processor")
                
                Spacer(minLength: 12)
                
                HomeChipView(ProcessorVM.cpuName)
                    .frame(maxWidth: .infinity)
                
                Spacer(minLength: 12)
                
                VStack(alignment: .leading, spacing: 2) {
                    HomeValueText(String(processor.coreCount), suffix: "cores")
                    
                    Text(ProcessorVM.techNode)
                        .footnote()
                        .secondary()
                        .lineLimit(1)
                }
            }
        }
    }
}
