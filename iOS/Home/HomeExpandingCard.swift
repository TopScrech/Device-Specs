#if os(iOS)
import SwiftUI

/// Opens a page by growing the tile into it, like the cards in the App Store
struct HomeExpandingCard<Tile: View, Page: View>: View {
    private let tile: (_ isNameHidden: Bool) -> Tile
    private let page: (HomeTileExpansion) -> Page
    
    init(
        @ViewBuilder tile: @escaping (_ isNameHidden: Bool) -> Tile,
        @ViewBuilder page: @escaping (HomeTileExpansion) -> Page
    ) {
        self.tile = tile
        self.page = page
    }
    
    @State private var frame = CGRect.zero
    @State private var isPresented = false
    @State private var isTileHidden = false
    
    var body: some View {
        Button(action: open) {
            tile(false)
        }
        .buttonStyle(.plain)
        .opacity(isTileHidden ? 0 : 1)
        .onGeometryChange(for: CGRect.self) {
            $0.frame(in: .global)
        } action: {
            frame = $0
        }
        // Without the explicit capture, the first presentation would still get the initial empty frame
        .fullScreenCover(isPresented: $isPresented) { [frame] in
            HomeExpandedView(sourceFrame: frame, isSourceHidden: $isTileHidden, onCollapse: close, tile: tile, page: page)
                .presentationBackground(.clear)
        }
    }
    
    private func open() {
        // The expanded view starts as an exact copy of the tile, so the cover itself is not animated
        withTransaction(\.disablesAnimations, true) {
            isPresented = true
        }
    }
    
    private func close() {
        withTransaction(\.disablesAnimations, true) {
            isTileHidden = false
            isPresented = false
        }
    }
}
#endif
