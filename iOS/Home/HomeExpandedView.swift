#if os(iOS)
import SwiftUI

/// A page that grows out of a tile and collapses back into it
///
/// A copy of the tile travels between its place on the Home screen and its place in the list,
/// while the page is revealed behind it. The page itself never moves, as its margins and toolbar
/// depend on its position on the screen
struct HomeExpandedView<Tile: View, Page: View>: View {
    @ObservedObject private var store = ValueStore.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var layoutDirection
    
    /// Frame of the tile on the Home screen
    let sourceFrame: CGRect
    @Binding var isSourceHidden: Bool
    let onCollapse: () -> Void
    @ViewBuilder let tile: (_ isNameHidden: Bool) -> Tile
    @ViewBuilder let page: (HomeTileExpansion) -> Page
    
    @State private var phase = HomeExpansionPhase.measuring
    
    /// 0 when the view looks like the tile, 1 when it fills the screen
    @State private var progress = 0.0
    @State private var opacity = 1.0
    
    /// Shared by the moving tile and the one in the list, so that they always look the same
    @State private var isTileNameHidden = false
    @GestureState private var isDragging = false
    
    /// Frame of the tile in the list
    @State private var listFrame: CGRect?
    @State private var width = 0.0
    
    private var animation: Animation {
        reduceMotion ? .easeInOut(duration: 0.25) : .spring(duration: 0.5, bounce: 0.3)
    }
    
    private var targetFrame: CGRect {
        listFrame ?? sourceFrame
    }
    
    private var expansion: HomeTileExpansion {
        HomeTileExpansion(
            isTileHidden: phase != .expanded,
            isNameHidden: isTileNameHidden,
            onFrameChange: updateListFrame
        )
    }
    
    private var motion: HomeTileMotion {
        HomeTileMotion(progress: progress, growth: targetFrame.height - sourceFrame.height)
    }
    
    private var tileFrame: CGRect {
        sourceFrame.interpolated(to: targetFrame, progress: progress)
    }
    
    var body: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(progress)
                .ignoresSafeArea()
                .accessibilityHidden(true)
            
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                NavigationStack {
                    page(expansion)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Close", systemImage: "xmark", action: collapse)
                                    .keyboardShortcut(.cancelAction)
                            }
                        }
                        // The moving tile does not follow the list, so scrolling waits until it is gone
                        .scrollDisabled(phase != .expanded)
                        .simultaneousGesture(edgeDrag)
                }
                .modifier(HomePageFade(progress: progress))
                
                tile(isTileNameHidden)
                    .environment(\.homeTileMotion, motion)
                    // Moves the tile as a whole instead of animating its icon and texts one by one
                    .geometryGroup()
                    .modifier(HomeMovingTileWidth(source: sourceFrame, target: targetFrame, progress: progress))
                    .frame(height: tileFrame.height)
                    .position(x: 0, y: tileFrame.midY)
                    .ignoresSafeArea()
                    .opacity(phase == .expanded ? 0 : 1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .mask {
                HomeExpansionShape(source: sourceFrame, tile: targetFrame, progress: progress)
                    .ignoresSafeArea()
            }
        }
        .opacity(opacity)
        .statusBarHidden(!store.showStatusBar)
        .accessibilityAction(.escape, collapse)
        .onGeometryChange(for: Double.self) {
            $0.size.width
        } action: {
            width = $0
        }
        .onChange(of: isDragging) {
            // The system can cancel the drag without ending it
            if !isDragging, phase == .dragging {
                settle()
            }
        }
        .task {
            await expand()
        }
    }
    
    /// Follows a swipe from the leading edge, as the page has no back gesture of its own
    private var edgeDrag: some Gesture {
        DragGesture(coordinateSpace: .global)
            .updating($isDragging) { _, isDragging, _ in
                isDragging = true
            }
            .onChanged {
                guard phase == .expanded || phase == .dragging, startsAtLeadingEdge($0), !reduceMotion else {
                    return
                }
                
                if phase == .expanded {
                    prepareMovingTile()
                    phase = .dragging
                }
                
                progress = 1 - 0.35 * min(1, max(0, inwardDistance($0.translation)) / 250)
            }
            .onEnded {
                guard startsAtLeadingEdge($0) else {
                    return
                }
                
                if inwardDistance($0.predictedEndTranslation) > 120 {
                    collapse()
                } else if phase == .dragging {
                    settle()
                }
            }
    }
    
    private func startsAtLeadingEdge(_ value: DragGesture.Value) -> Bool {
        let x = value.startLocation.x
        return (layoutDirection == .rightToLeft ? width - x : x) < 30
    }
    
    private func inwardDistance(_ translation: CGSize) -> Double {
        layoutDirection == .rightToLeft ? -translation.width : translation.width
    }
    
    private func updateListFrame(_ frame: CGRect) {
        switch phase {
        case .measuring, .expanded:
            listFrame = frame
            
        case .expanding, .dragging, .collapsing:
            break
        }
    }
    
    /// Makes the moving tile start right above the screen when the one in the list is scrolled further away
    private func prepareMovingTile() {
        guard phase == .expanded, let listFrame, listFrame.maxY < 0 else {
            return
        }
        
        self.listFrame = listFrame.offsetBy(dx: 0, dy: -listFrame.maxY)
    }
    
    /// Waits until the list is laid out and its tile stays in place, until then the view looks just like the tile
    private func waitForLayout() async {
        var previous: CGRect?
        var stableCount = 0
        
        for _ in 0..<30 {
            try? await Task.sleep(for: .seconds(1.0 / 60))
            
            stableCount = listFrame != nil && listFrame == previous ? stableCount + 1 : 0
            previous = listFrame
            
            if stableCount == 2 {
                return
            }
        }
    }
    
    private func expand() async {
        guard phase == .measuring else {
            return
        }
        
        if reduceMotion {
            opacity = 0
            progress = 1
            isTileNameHidden = true
        }
        
        await waitForLayout()
        
        isSourceHidden = !reduceMotion
        settle()
    }
    
    private func settle() {
        phase = .expanding
        
        // Starts as the tile lands and ends before the spring is removed, as a row of the list
        // would not animate the change after replacing the moving tile
        withAnimation(.smooth(duration: 0.35).delay(0.25)) {
            isTileNameHidden = true
        }
        
        withAnimation(animation, completionCriteria: .removed) {
            progress = 1
            opacity = 1
        } completion: {
            if phase == .expanding {
                phase = .expanded
            }
        }
    }
    
    private func collapse() {
        guard phase != .measuring, phase != .collapsing else {
            return
        }
        
        prepareMovingTile()
        phase = .collapsing
        
        // The cover is removed only after the spring has settled exactly on the tile
        withAnimation(animation, completionCriteria: .removed) {
            if reduceMotion {
                opacity = 0
            } else {
                progress = 0
                isTileNameHidden = false
            }
        } completion: {
            onCollapse()
        }
    }
}

#Preview {
    @Previewable @State var isSourceHidden = false
    
    HomeExpandedView(
        sourceFrame: CGRect(x: 16, y: 300, width: 361, height: 144),
        isSourceHidden: $isSourceHidden,
        onCollapse: {},
        tile: { HomeSystemTile(isNameHidden: $0) },
        page: { SystemSpecs($0) }
    )
        .environment(SystemVM())
        .environment(SoftwareUpdateVM())
        .darkSchemePreferred()
}
#endif
