#if os(iOS) || os(tvOS)
import SwiftUI

/// How far a tile has grown into its page, for the tiles that change their layout on the way
nonisolated struct HomeTileMotion {
    /// 0 on the Home screen, 1 on the page
    var progress = 0.0
    
    /// How much taller the tile is on the page than on the Home screen
    var growth = 0.0
}

extension EnvironmentValues {
    @Entry var homeTileMotion = HomeTileMotion()
}
#endif
