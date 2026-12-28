import Foundation
import Device

@Observable
final class ProcessorVM {
    private let info = ProcessInfo.processInfo
    private static let cpu = Device.current.cpu
    
    var cpuNameAndTechnology: String {
        "\(ProcessorVM.cpuName) (\(ProcessorVM.techNode))"
    }
    
    var microArch: String {
        if ProcessorVM.cpuName.contains("Fusion") {
            "Fusion"
        } else if ProcessorVM.cpuName.contains("Bionic") {
            "Bionic"
        } else {
            "-"
        }
    }
    
    static var neuralEngineTOPS: String {
        ProcessorVM.cpu?.neuralEngineTOPS ?? "-"
    }
    
    static var neuralEngineCores: String {
        Device.current.neuralEngineCores() ?? "-"
    }
    
    /// Built into the GPU cores, nil for unknown chips
    static var hasNeuralAccelerators: Bool? {
        ProcessorVM.cpu?.hasNeuralAccelerators
    }
    
    static var gpuCores: String? {
        Device.current.gpuCoreCount.map(String.init)
    }
    
    static var cpuName: String {
        ProcessorVM.cpu?.description ?? "Unknown"
    }
    
    static var techNode: String {
        ProcessorVM.cpu?.techNode ?? "Unknown"
    }
    
    static var transistorCount: String? {
        ProcessorVM.cpu?.transistorCount
    }
    
    static var clockSpeed: String {
        ProcessorVM.cpu?.maxClockSpeed ?? "Unknown"
    }
    
    static var hasNeuralEngine: Bool {
        neuralEngineCores != "-" || neuralEngineTOPS != "-"
    }
    
    var instructionSet: String {
        ProcessorVM.cpu?.instructionSet ?? "Unknown"
    }
    
    var cpuUsage: [Double] = []
    
    var averageCPUUsage: Double {
        cpuUsage.isEmpty ? 0 : cpuUsage.reduce(0, +) / Double(cpuUsage.count)
    }
    
    private static let host = mach_host_self()
    
    /// Ticks of every core at the last measurement, in the order of the `CPU_STATE` constants
    @ObservationIgnored private var previousTicks: [[UInt32]] = []
    
    var cores: Int {
        info.processorCount
    }
    
    /// Cores by type, nil for chips with a single core type
    static var coreTypes: CPUCores? {
        ValueStore.debugValue(
            Device.current.cpuCores,
            override: Device.current.identifier.hasPrefix("iPad") ? CPUCores(super: 4, efficiency: 6) : CPUCores(super: 2, efficiency: 4)
        )
    }
    
    /// The system sees only half of the A10 cores, as one type runs at a time
    var coreCount: Int {
        ProcessorVM.coreTypes?.total ?? cores
    }
    
    var activeCores: Int {
        info.activeProcessorCount
    }
    
    /// Mentions active cores only when some are not
    var coreCountDescription: String {
        activeCores == cores ? String(coreCount) : "\(coreCount) (\(activeCores) active)"
    }
    
#if os(iOS)
    @available(iOS 18, *)
    var isCertifiedForPerformanceGaming: Bool {
        info.isDeviceCertified(for: .iPhonePerformanceGaming)
    }
#endif
    
    var arch: String {
#if arch(arm64)
        "arm64"
#elseif arch(x86_64)
        "x86_64"
#elseif arch(i386)
        "i386"
#elseif arch(arm)
        "arm"
#else
        "unknown"
#endif
    }
    
    /// Measures the load every second until the task is cancelled
    func monitorCPUUsage() async {
        while !Task.isCancelled {
            cpuUsagePerCore()
            
            try? await Task.sleep(for: .seconds(1))
        }
    }
    
    /// Load of every core since the last call, or since boot for the first one
    func cpuUsagePerCore() {
        var coreCount: natural_t = 0
        var info: processor_info_array_t?
        var infoCount: mach_msg_type_number_t = 0
        
        let result = host_processor_info(Self.host, PROCESSOR_CPU_LOAD_INFO, &coreCount, &info, &infoCount)
        
        guard result == KERN_SUCCESS, let info else {
            return
        }
        
        defer {
            let size = vm_size_t(infoCount) * vm_size_t(MemoryLayout<integer_t>.stride)
            vm_deallocate(mach_task_self_, vm_address_t(UInt(bitPattern: info)), size)
        }
        
        let stateCount = Int(CPU_STATE_MAX)
        
        let ticks = (0..<Int(coreCount)).map { core in
            (0..<stateCount).map { state in
                UInt32(bitPattern: info[core * stateCount + state])
            }
        }
        
        let hasPrevious = previousTicks.count == ticks.count
        
        cpuUsage = ticks.enumerated().map { core, current in
            // The counters wrap around
            let elapsed = current.enumerated().map { state, value in
                Double(hasPrevious ? value &- previousTicks[core][state] : value)
            }
            
            let total = elapsed.reduce(0, +)
            
            return total > 0 ? 1 - elapsed[Int(CPU_STATE_IDLE)] / total : 0
        }
        
        previousTicks = ticks
    }
}
