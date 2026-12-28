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
                
                HomeChipView(ProcessorVM.cpuName)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.vertical, 8)
                
                VStack(alignment: .leading, spacing: 2) {
                    HomeValueText(String(processor.coreCount), suffix: "cores")
                    
                    Text(ProcessorVM.techNode)
                        .footnote()
                        .secondary()
                        .lineLimit(1)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityValue(Text(verbatim: ProcessorVM.cpuName))
        }
    }
}
