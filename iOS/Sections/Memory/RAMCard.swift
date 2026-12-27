import SwiftUI

struct RAMCard: View {
    @Environment(MemoryVM.self) private var vm
    
    var body: some View {
        MemoryUsageCard(
            "RAM",
            detail: vm.memoryType == "Unknown" ? nil : vm.memoryType,
            total: vm.totalRAM,
            used: vm.usedRAM,
            free: vm.freeRAM,
            usage: vm.ramUsage,
            tint: Gradient(colors: [.blue, .cyan]),
            color: .cyan
        )
    }
}
