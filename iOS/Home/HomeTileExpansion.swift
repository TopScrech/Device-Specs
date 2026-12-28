#if os(iOS) || os(tvOS)
import CoreGraphics

/// What a page needs to know about the tile it grows out of
struct HomeTileExpansion {
    /// Whether a moving copy of the tile is currently shown in place of the one in the list
    var isTileHidden = false
    
    /// Whether the tile shows only its value, as the page already has a title
    var isNameHidden = false
    
    /// Reports the global frame of the tile in the list
    var onFrameChange: (CGRect) -> Void = { _ in }
    
#if os(tvOS)
    /// Reports whether the tile in the list looks focused
    var onHighlightChange: (Bool) -> Void = { _ in }
#endif
}
#endif
