import SwiftUI

/// Tiles with the same column count and spacing as the ones of the home screen
struct TestGrid<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    @ViewBuilder let content: Content
    
    private var columns: [GridItem] {
#if os(visionOS)
        // Windows can be resized freely, but their size class is always regular
        [GridItem(.adaptive(minimum: 200), spacing: 12)]
#else
        Array(
            repeating: GridItem(.flexible(), spacing: 12),
            count: horizontalSizeClass == .regular ? 4 : 2
        )
#endif
    }
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            content
        }
    }
}
