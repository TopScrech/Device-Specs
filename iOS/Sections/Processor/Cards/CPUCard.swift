import SwiftUI

/// The place on the page where the processor tile lands
struct CPUCard: View {
    private let expansion: HomeTileExpansion
    
    init(_ expansion: HomeTileExpansion) {
        self.expansion = expansion
    }
    
    var body: some View {
        HomeProcessorTile()
            .environment(\.homeTileMotion, HomeTileMotion(progress: 1))
            .opacity(expansion.isTileHidden ? 0 : 1)
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                expansion.onFrameChange($0)
            }
    }
}
