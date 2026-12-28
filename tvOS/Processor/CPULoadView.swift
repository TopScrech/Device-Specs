import ScrechKit

/// Average load with the live load of every core below
struct CPULoadView: View {
    @Environment(ProcessorVM.self) private var vm
    
    var body: some View {
        VStack {
            CPULoadText()
                .largeTitle(.bold)
            
            CpuUsageChart(vm.cpuUsage)
        }
        .navigationTitle("CPU load")
        .task {
            await vm.monitorCPUUsage()
        }
    }
}

#Preview {
    NavigationStack {
        CPULoadView()
    }
    .environment(ProcessorVM())
    .darkSchemePreferred()
}
