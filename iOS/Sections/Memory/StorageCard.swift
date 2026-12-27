import SwiftUI

struct StorageCard: View {
    @Environment(MemoryVM.self) private var vm
    
    var body: some View {
        MemoryUsageCard(
            "Storage",
            total: vm.totalDisk,
            used: vm.usedDisk,
            free: vm.freeDisk,
            opportunistic: vm.freeDiskForOpportunisticUsage,
            usage: vm.diskUsage,
            tint: Gradient(colors: [.indigo, .blue]),
            color: .indigo
        )
    }
}
