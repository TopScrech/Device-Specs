import ScrechKit

struct HomeMemoryCard: View {
    @Environment(MemoryVM.self) private var memory
    
#if os(tvOS)
    private let barWidth = 160.0
    private let barHeight = 200.0
#else
    private let barWidth = 96.0
    private let barHeight = 120.0
#endif
    
    var body: some View {
        HomeCardLink {
            MemorySpecs()
                .environment(memory)
        } label: {
            VStack(alignment: .leading) {
                HomeCardHeader("Memory")
                
                HomeUsageBar(memory.ramUsage ?? 0, axis: .vertical)
                    .frame(maxWidth: barWidth, minHeight: barHeight, maxHeight: .infinity)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                
                VStack(alignment: .leading, spacing: 2) {
                    HomeValueText(memory.totalRAM)
                    
                    Text("\(Text("Used")) \(memory.usedRAMSize)")
                        .footnote()
                        .secondary()
                        .lineLimit(1)
                }
            }
        }
    }
}
