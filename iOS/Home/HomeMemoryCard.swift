import ScrechKit

struct HomeMemoryCard: View {
    @Environment(MemoryVM.self) private var memory
    
    var body: some View {
        HomeCardLink {
            MemorySpecs()
                .environment(memory)
        } label: {
            VStack(alignment: .leading) {
                HomeCardHeader("Memory")
                
                HomeUsageBar(memory.ramUsage ?? 0, axis: .vertical)
                    .frame(maxWidth: 96, minHeight: 120, maxHeight: .infinity)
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
