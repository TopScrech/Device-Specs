import ScrechKit

struct NeuralEngineCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Neural Engine")
                .headline()
            
            VStack(spacing: 10) {
                if ProcessorVM.neuralEngineCores != "-" {
                    SpecRow("Core count", value: ProcessorVM.neuralEngineCores)
                }
                
                if ProcessorVM.neuralEngineTOPS != "-" {
                    SpecRow("TOPS", value: ProcessorVM.neuralEngineTOPS)
                }
                
                if let hasNeuralAccelerators = ProcessorVM.hasNeuralAccelerators {
                    SpecRow("Neural Accelerators", value: hasNeuralAccelerators.yesOrNo())
                }
            }
        }
        .homeCard()
    }
}
