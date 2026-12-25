#if os(iOS)
import SwiftUI

/// The place in a list where an expanded tile lands
struct HomeTileRow<Tile: View>: View {
    private let expansion: HomeTileExpansion
    private let tile: Tile
    
    init(_ expansion: HomeTileExpansion, @ViewBuilder tile: () -> Tile) {
        self.expansion = expansion
        self.tile = tile()
    }
    
    var body: some View {
        tile
            .opacity(expansion.isTileHidden ? 0 : 1)
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                expansion.onFrameChange($0)
            }
            .accessibilityElement(children: .combine)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
    }
}
#endif
