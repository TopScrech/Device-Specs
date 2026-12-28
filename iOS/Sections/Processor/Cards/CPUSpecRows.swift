#if os(iOS)
import ScrechKit

struct CPUSpecRows: View {
    @Environment(ProcessorVM.self) private var vm
    
    var body: some View {
        VStack(spacing: 10) {
            SpecRow("Core count", value: vm.coreCountDescription)
            
            if let coreTypes = ProcessorVM.coreTypes {
                if coreTypes.super > 0 {
                    SpecRow("Super cores", value: String(coreTypes.super))
                }
                
                if coreTypes.performance > 0 {
                    SpecRow("Performance cores", value: String(coreTypes.performance))
                }
                
                if coreTypes.efficiency > 0 {
                    SpecRow("Efficiency cores", value: String(coreTypes.efficiency))
                }
            }
            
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
}
#endif
