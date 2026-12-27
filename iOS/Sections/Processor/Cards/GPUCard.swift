import ScrechKit
import Metal

struct GPUCard: View {
    private let device = MTLCreateSystemDefaultDevice()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("GPU")
                .headline()
            
            if let device {
                VStack(spacing: 10) {
                    if !device.architecture.name.isEmpty {
                        SpecRow("Architecture", value: device.architecture.name)
                    }
                    
                    if let gpuCores = ProcessorVM.gpuCores {
                        SpecRow("Core count", value: gpuCores)
                    }
                    
                    SpecRow("Unified memory", value: device.hasUnifiedMemory.yesOrNo())
                    
                    SpecRow("Raytracing", value: device.supportsRaytracing.yesOrNo())
                }
                
                Divider()
                
                SpecCardLink("Supported GPU families") {
                    GPUFamilies()
                }
            } else {
                Text("Metal is not supported on this device")
                    .subheadline()
                    .secondary()
            }
        }
        .homeCard()
    }
}
