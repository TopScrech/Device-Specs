import FoundationModels

@available(iOS 26, *)
struct GetCPUInfo: Tool {
    let name = "getCPUInfo"
    let description = "Gets information about the CPU of this device"
    
    @Generable
    struct Arguments {}
    
    func call(arguments: Arguments) async throws -> CPUInfo {
        let vm = await ProcessorVM()
        
        return await CPUInfo(
            name: ProcessorVM.cpuName,
            technode: ProcessorVM.techNode,
            clockSpeed: ProcessorVM.clockSpeed,
            coreCount: vm.coreCount,
            superCores: ProcessorVM.coreTypes?.super,
            performanceCores: ProcessorVM.coreTypes?.performance,
            efficiencyCores: ProcessorVM.coreTypes?.efficiency,
            instructionSet: vm.instructionSet,
            neuralEngineCores: ProcessorVM.neuralEngineCores,
            neuralEngineTOPS: ProcessorVM.neuralEngineTOPS
        )
    }
}
