import ScrechKit

/// Live load of every core
struct CPULoadCard: View {
    @Environment(ProcessorVM.self) private var vm
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text("CPU load")
                    .headline()
                
                Spacer()
                
                Text(vm.averageCPUUsage, format: .percent.precision(.fractionLength(0)))
                    .subheadline()
                    .secondary()
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .animation(.smooth, value: vm.averageCPUUsage)
            }
            .accessibilityElement(children: .combine)
            
            HStack(spacing: 8) {
                ForEach(vm.cpuUsage.indices, id: \.self) {
                    CPUCoreBar(core: $0 + 1, usage: vm.cpuUsage[$0])
                }
            }
        }
        .homeCard()
        .task {
            await vm.monitorCPUUsage()
        }
    }
}
