#if os(iOS) || os(tvOS)
import SwiftUI

/// A page that grows out of a tile and collapses back into it
///
/// A copy of the tile travels between its place on the Home screen and its place in the list,
/// while the page is revealed behind it. The page itself never moves, as its margins and toolbar
/// depend on its position on the screen
struct HomeExpandedView<Tile: View, Page: View>: View {
#if os(iOS)
    @ObservedObject private var store = ValueStore.shared
#endif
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
    
#if os(iOS)
    @GestureState private var isDragging = false
#else
    @State private var isTileHighlighted = true
#endif
    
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
#if os(tvOS)
        HomeTileExpansion(
            isTileHidden: phase != .expanded,
            isNameHidden: isTileNameHidden,
            onFrameChange: updateListFrame,
            onHighlightChange: updateHighlight
        )
#else
        HomeTileExpansion(
            isTileHidden: phase != .expanded,
            isNameHidden: isTileNameHidden,
            onFrameChange: updateListFrame
        )
#endif
    }
    
    /// Frame of the tile as it looks on the Home screen, where the focused one is larger on tvOS
    private var visibleSourceFrame: CGRect {
#if os(tvOS)
        let growth = HomeCardMetrics.focusScale - 1
        return sourceFrame.insetBy(dx: -sourceFrame.width * growth / 2, dy: -sourceFrame.height * growth / 2)
#else
        sourceFrame
#endif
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
#if os(tvOS)
                HomeBackgroundView()
#else
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
#endif
                
                NavigationStack {
                    page(expansion)
#if os(tvOS)
                        // Pages opened from this one still go back as usual
                        .onExitCommand(perform: collapse)
                        .scrollDisabled(phase != .expanded)
#else
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button("Close", systemImage: "xmark", action: collapse)
                                    .keyboardShortcut(.cancelAction)
                            }
                        }
                        // The moving tile does not follow the list, so scrolling waits until it is gone
                        .scrollDisabled(phase != .expanded)
                        .simultaneousGesture(edgeDrag)
#endif
                }
                .modifier(HomePageFade(progress: progress))
                
                tile(isTileNameHidden)
                    .environment(\.homeTileMotion, motion)
#if os(tvOS)
                    .homeFocusSurface(isTileHighlighted)
                    .scaleEffect(1 + (HomeCardMetrics.focusScale - 1) * (1 - progress))
#endif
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
                HomeExpansionShape(source: visibleSourceFrame, tile: targetFrame, progress: progress)
                    .ignoresSafeArea()
            }
        }
        .opacity(opacity)
#if os(iOS)
        .statusBarHidden(!store.showStatusBar)
#endif
        .accessibilityAction(.escape, collapse)
#if os(iOS)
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
#endif
        .task {
            await expand()
        }
    }
    
#if os(tvOS)
    private func updateHighlight(_ isHighlighted: Bool) {
        if phase == .expanded {
            isTileHighlighted = isHighlighted
        }
    }
#else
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
#endif
    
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
#if os(tvOS)
                isTileHighlighted = true
#endif
            }
        } completion: {
            onCollapse()
        }
    }
}

#if os(iOS)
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
#endif
