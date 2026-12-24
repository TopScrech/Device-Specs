import ScrechKit

struct HomeStorageCard: View {
    @Environment(MemoryVM.self) private var memory
    
    var body: some View {
        HomeCardLink {
            MemorySpecs()
                .environment(memory)
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    HomeCardHeader("Storage")
                    
                    Spacer()
                    
                    Text(memory.totalDisk)
                        .footnote()
                        .secondary()
                }
                
                Spacer(minLength: 0)
                
                HomeValueText(memory.freeDiskSize, suffix: "free")
                
                HomeUsageBar(memory.diskUsage ?? 0, axis: .horizontal)
            }
        }
    }
}
