import SwiftUI

/// Processor specs for platforms without cards
struct ProcessorList: View {
    @Environment(ProcessorVM.self) private var vm
    
    var body: some View {
        List {
            Section("CPU") {
                LabeledContent("CPU", value: ProcessorVM.cpuName)
                LabeledContent("Microarchitecture", value: vm.microArch)
                LabeledContent("Technology node", value: ProcessorVM.techNode)
                
                if let transistorCount = ProcessorVM.transistorCount {
                    LabeledContent("Transistors", value: transistorCount)
                }
                
                LabeledContent("Architecture", value: vm.arch)
                LabeledContent("Core count", value: "\(vm.cores) (\(vm.activeCores) active)")
                LabeledContent("Max. clock speed", value: ProcessorVM.clockSpeed)
                LabeledContent("Instruction set", value: vm.instructionSet)
            }
            
            Section("Neural Engine") {
                LabeledContent("Core count", value: ProcessorVM.neuralEngineCores)
                LabeledContent("TOPS", value: ProcessorVM.neuralEngineTOPS)
                
                if let hasNeuralAccelerators = ProcessorVM.hasNeuralAccelerators {
                    LabeledContent("Neural Accelerators", value: hasNeuralAccelerators.yesOrNo())
                }
            }
            
#if !os(watchOS)
            Section("GPU") {
                if let device = MTLCreateSystemDefaultDevice() {
                    LabeledContent("GPU", value: device.name)
                    LabeledContent("Architecture", value: device.architecture.name)
                    
                    if let gpuCores = ProcessorVM.gpuCores {
                        LabeledContent("Core count", value: gpuCores)
                    }
                    
                    LabeledContent("Unified memory", value: device.hasUnifiedMemory.yesOrNo())
                    LabeledContent("Raytracing", value: device.supportsRaytracing ? "Supported" : "Unsupported")
                    
                    NavigationLink("Supported GPU families") {
                        GPUFamilies()
                    }
                } else {
                    Text("Metal is not supported on this device")
                }
            }
#endif
            
#if os(tvOS)
            NavigationLink("CPU load") {
                CpuUsageChart(vm.cpuUsage)
                    .navigationTitle("CPU load")
            }
#else
            Section("CPU load") {
                CpuUsageChart(vm.cpuUsage)
            }
#endif
        }
        .scrollIndicators(.never)
        .refreshableTask {
            vm.cpuUsagePerCore()
        }
    }
}
