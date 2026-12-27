#if os(iOS)
import ScrechKit

/// The processor tile, shown on the Home screen and, grown into the CPU card, at the top of the processor specs
struct HomeProcessorTile: View {
    @Environment(ProcessorVM.self) private var processor
    @Environment(\.homeTileMotion) private var motion
    
    var body: some View {
        HomeProcessorTileLayout(progress: motion.progress, growth: motion.growth) {
            HomeCardHeader("Processor")
                .modifier(HomePageFade(progress: 1 - motion.progress))
                .accessibilityHidden(motion.progress > 0)
            
            ZStack {
                HomeChipView(ProcessorVM.cpuName)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: ProcessorVM.cpuName))
            
            VStack(alignment: .leading, spacing: 2) {
                HomeValueText(String(processor.coreCount), suffix: "cores")
                
                Text(ProcessorVM.techNode)
                    .footnote()
                    .secondary()
                    .lineLimit(1)
            }
            .modifier(HomePageFade(progress: 1 - motion.progress))
            .accessibilityHidden(motion.progress > 0)
            
            CPUSpecRows()
                .fixedSize(horizontal: false, vertical: true)
                // Reveals the rows as the tile grows instead of letting them stick out of it
                .frame(minHeight: 0, maxHeight: .infinity, alignment: .top)
                .clipped()
                .modifier(HomePageFade(progress: motion.progress))
                .accessibilityHidden(motion.progress < 1)
        }
        .homeCard()
    }
}

#Preview {
    HomeProcessorTile()
        .frame(width: 176)
        .fixedSize(horizontal: false, vertical: true)
        .environment(ProcessorVM())
        .darkSchemePreferred()
}
#endif
