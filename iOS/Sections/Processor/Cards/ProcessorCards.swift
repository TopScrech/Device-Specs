import ScrechKit

struct ProcessorCards: View {
    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 340), spacing: 12)], spacing: 12) {
                CPUCard()
                
                CPULoadCard()
                
                GPUCard()
                
                if ProcessorVM.hasNeuralEngine {
                    NeuralEngineCard()
                }
            }
            // Two columns at most, so the cards fill every row
            .frame(maxWidth: 1000)
            .padding(.horizontal)
            .padding(.bottom)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemGroupedBackground))
        .scrollIndicators(.never)
    }
}
