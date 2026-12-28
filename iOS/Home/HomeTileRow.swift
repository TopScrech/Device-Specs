#if os(iOS) || os(tvOS)
import SwiftUI

/// The place in a list where an expanded tile lands
struct HomeTileRow<Tile: View>: View {
    private let expansion: HomeTileExpansion
    private let tile: Tile
    
    init(_ expansion: HomeTileExpansion, @ViewBuilder tile: () -> Tile) {
        self.expansion = expansion
        self.tile = tile()
    }
    
#if os(tvOS)
    @FocusState private var isFocused: Bool
    
    /// Keeps the look of the moving tile until the focus arrives
    @State private var wasFocused = false
    
    private var isHighlighted: Bool {
        isFocused || !wasFocused
    }
#endif
    
    var body: some View {
        tile
#if os(tvOS)
            .homeFocusSurface(isHighlighted)
#endif
            .opacity(expansion.isTileHidden ? 0 : 1)
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                expansion.onFrameChange($0)
            }
            .accessibilityElement(children: .combine)
#if os(tvOS)
            // Takes the focus, so that the Menu button reaches the page
            .focusable()
            .focused($isFocused)
            .onChange(of: isFocused) {
                if isFocused {
                    wasFocused = true
                }
            }
            .onChange(of: isHighlighted) {
                expansion.onHighlightChange(isHighlighted)
            }
            .onChange(of: expansion.isTileHidden) {
                if !expansion.isTileHidden {
                    isFocused = true
                }
            }
#endif
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
    }
}
#endif
