import SwiftUI

struct ProcessorSpecs: View {
#if os(iOS)
    private let expansion: HomeTileExpansion
    
    init(_ expansion: HomeTileExpansion = HomeTileExpansion()) {
        self.expansion = expansion
    }
#endif
    
    var body: some View {
        Group {
#if os(iOS)
            ProcessorCards(expansion)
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
