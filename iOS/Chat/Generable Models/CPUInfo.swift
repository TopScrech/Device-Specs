import FoundationModels

@Generable
@available(iOS 26, *)
struct CPUInfo {
    @Guide(description: "Name of the CPU")
    let name: String
    
    @Guide(description: "Technode of the CPU, represented in nm (nanometers)")
    let technode: String
    
    @Guide(description: "Clock speed of the CPU")
    let clockSpeed: String
    
    @Guide(description: "Total number of CPU cores")
    let coreCount: Int
    
    @Guide(description: "Number of super cores, the fastest type, nil when unknown")
    let superCores: Int?
    
    @Guide(description: "Number of performance cores, nil when unknown")
    let performanceCores: Int?
    
    @Guide(description: "Number of efficiency cores, nil when unknown")
    let efficiencyCores: Int?
    
    @Guide(description: "Instruction set of the CPU")
    let instructionSet: String
    
    @Guide(description: "Amount of neural engine cores")
    let neuralEngineCores: String
    
    @Guide(description: "Performance of the neural engine, represented in TOPS (trillion operations per second)")
    let neuralEngineTOPS: String
}
