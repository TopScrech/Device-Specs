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
    
    var instructionSet: String {
        ProcessorVM.cpu?.instructionSet ?? "Unknown"
    }
    
    var cpuUsage: [Double] = []
    
    var cores: Int {
        info.processorCount
    }
    
    var coreCount: Int {
        ValueStore.debugValue(cores, override: Device.current.identifier.hasPrefix("iPad") ? 10 : 6)
    }
    
    var activeCores: Int {
        info.activeProcessorCount
    }
    
    var processName: String {
        info.processName
    }
    
    var environment: [String: String] {
        info.environment
    }
    
    var hostName: String {
        info.hostName
    }
    
    var processIdentifier: String {
        info.processIdentifier.description
    }
    
    var arguments: [String] {
        info.arguments
    }
    
#if os(iOS)
    @available(iOS 18, *)
    var performanceProfile: String {
        if info.hasPerformanceProfile(.sustained) {
            "Sustained"
        } else if info.hasPerformanceProfile(.default) {
            "Default"
        } else {
            "-"
        }
    }
    
    @available(iOS 18, *)
    var iphonePerformanceGamingSertified: Bool {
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
    
    func cpuUsagePerCore() {
        var numCPUsU: UInt32 = 0
        var cpuInfo: processor_info_array_t!
        var numCPUInfo: mach_msg_type_number_t = 0
        let processorCount = ProcessInfo.processInfo.processorCount
        
        let result = host_processor_info(mach_host_self(), (PROCESSOR_CPU_LOAD_INFO), &numCPUsU, &cpuInfo, &numCPUInfo)
        
        guard result == KERN_SUCCESS else {
            return
        }
        
        var coreUsage = [Double]()
        
        for i in 0..<processorCount {
            let user = Double(cpuInfo[Int(CPU_STATE_MAX * Int32(i) + CPU_STATE_USER)])
            let system = Double(cpuInfo[Int(CPU_STATE_MAX * Int32(i) + CPU_STATE_SYSTEM)])
            let idle = Double(cpuInfo[Int(CPU_STATE_MAX * Int32(i) + CPU_STATE_IDLE)])
            let nice = Double(cpuInfo[Int(CPU_STATE_MAX * Int32(i) + CPU_STATE_NICE)])
            
            let total = user + system + idle + nice
            let usage = (user + system + nice) / total
            
            coreUsage.append(usage)
        }
        
        cpuUsage = coreUsage
    }
}
