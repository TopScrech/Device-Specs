import SwiftUI

/// Opens the system specs by growing the tile into the page, like the cards in the App Store
struct HomeSystemCard: View {
    @State private var frame = CGRect.zero
    @State private var isPresented = false
    @State private var isTileHidden = false
    
    var body: some View {
        Button(action: open) {
            HomeSystemTile()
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
            HomeSystemExpandedView(sourceFrame: frame, isSourceHidden: $isTileHidden, onCollapse: close)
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
