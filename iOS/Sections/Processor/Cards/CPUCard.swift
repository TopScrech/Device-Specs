import ScrechKit

struct CPUCard: View {
    @Environment(ProcessorVM.self) private var vm
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ZStack {
                HomeChipView(ProcessorVM.cpuName, hasGlow: false)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: ProcessorVM.cpuName))
            
            VStack(spacing: 10) {
                SpecRow("Core count", value: vm.coreCountDescription)
                
                SpecRow("Max. clock speed", value: ProcessorVM.clockSpeed)
                
                SpecRow("Technology node", value: ProcessorVM.techNode)
                
                if let transistorCount = ProcessorVM.transistorCount {
                    SpecRow("Transistors", value: transistorCount)
                }
                
                SpecRow("Architecture", value: vm.arch)
                
                if vm.microArch != "-" {
                    SpecRow("Microarchitecture", value: vm.microArch)
                }
                
                SpecRow("Instruction set", value: vm.instructionSet)
                
                if #available(iOS 18, *) {
                    SpecRow("Certified for iPhone performance gaming", value: vm.isCertifiedForPerformanceGaming.yesOrNo())
                }
            }
        }
        .homeCard()
    }
}
