import SwiftUI

/// Processor specs for platforms without cards
struct ProcessorList: View {
    @Environment(ProcessorVM.self) private var vm
    
    var body: some View {
        List {
            Section("CPU") {
                LabeledContent("CPU", value: ProcessorVM.cpuName)
                    .focusableRow()
                
                LabeledContent("Microarchitecture", value: vm.microArch)
                    .focusableRow()
                
                LabeledContent("Technology node", value: ProcessorVM.techNode)
                    .focusableRow()
                
                if let transistorCount = ProcessorVM.transistorCount {
                    LabeledContent("Transistors", value: transistorCount)
                        .focusableRow()
                }
                
                LabeledContent("Architecture", value: vm.arch)
                    .focusableRow()
                
                LabeledContent("Core count", value: vm.coreCountDescription)
                    .focusableRow()
                
                if let coreTypes = ProcessorVM.coreTypes {
                    if coreTypes.super > 0 {
                        LabeledContent("Super cores", value: String(coreTypes.super))
                            .focusableRow()
                    }
                    
                    if coreTypes.performance > 0 {
                        LabeledContent("Performance cores", value: String(coreTypes.performance))
                            .focusableRow()
                    }
                    
                    if coreTypes.efficiency > 0 {
                        LabeledContent("Efficiency cores", value: String(coreTypes.efficiency))
                            .focusableRow()
                    }
                }
                
                LabeledContent("Max. clock speed", value: ProcessorVM.clockSpeed)
                    .focusableRow()
                
                LabeledContent("Instruction set", value: vm.instructionSet)
                    .focusableRow()
            }
            
            Section("Neural Engine") {
                LabeledContent("Core count", value: ProcessorVM.neuralEngineCores)
                    .focusableRow()
                
                LabeledContent("TOPS", value: ProcessorVM.neuralEngineTOPS)
                    .focusableRow()
                
                if let hasNeuralAccelerators = ProcessorVM.hasNeuralAccelerators {
                    LabeledContent("Neural Accelerators", value: hasNeuralAccelerators.yesOrNo())
                        .focusableRow()
                }
            }
            
#if !os(watchOS)
            Section("GPU") {
                if let device = MTLCreateSystemDefaultDevice() {
                    LabeledContent("GPU", value: device.name)
                        .focusableRow()
                    
                    LabeledContent("Architecture", value: device.architecture.name)
                        .focusableRow()
                    
                    if let gpuCores = ProcessorVM.gpuCores {
                        LabeledContent("Core count", value: gpuCores)
                            .focusableRow()
                    }
                    
                    LabeledContent("Unified memory", value: device.hasUnifiedMemory.yesOrNo())
                        .focusableRow()
                    
                    LabeledContent("Raytracing", value: device.supportsRaytracing ? "Supported" : "Unsupported")
                        .focusableRow()
                    
                    NavigationLink("Supported GPU families") {
                        GPUFamilies()
                    }
                } else {
                    Text("Metal is not supported on this device")
                        .focusableRow()
                }
            }
#endif
            
#if os(tvOS)
            NavigationLink {
                CPULoadView()
                    .environment(vm)
            } label: {
                LabeledContent("CPU load") {
                    CPULoadText()
                }
            }
#else
            Section("CPU load") {
                CpuUsageChart(vm.cpuUsage)
            }
#endif
        }
        .scrollIndicators(.never)
#if os(tvOS)
        .task {
            await vm.monitorCPUUsage()
        }
#else
        .refreshableTask {
            vm.cpuUsagePerCore()
        }
#endif
    }
}
