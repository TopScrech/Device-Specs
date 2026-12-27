import SwiftUI

struct ProcessorSpecs: View {
    var body: some View {
        Group {
#if os(iOS)
            ProcessorCards()
#else
            ProcessorList()
#endif
        }
        .navigationTitle("Processor")
    }
}

#Preview {
    NavigationStack {
        ProcessorSpecs()
    }
    .environment(ProcessorVM())
    .darkSchemePreferred()
}
