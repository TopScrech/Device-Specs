import ScrechKit

struct TouchTestView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var grid = TouchGrid()
    
    /// Resets even if the system cancels the gesture, unlike `onEnded`
    @GestureState private var touch: CGPoint?
    
    private var isTouching: Bool {
        touch != nil
    }
    
    var body: some View {
        ZStack {
            TouchGridCanvas(grid: grid, touches: touch.map { [$0] } ?? [])
                .contentShape(.rect)
                .onGeometryChange(for: CGSize.self) {
                    $0.size
                } action: {
                    grid = TouchGrid(size: $0)
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .updating($touch) { value, state, _ in
                            state = value.location
                        }
                        .onChanged {
                            grid.touch($0.location)
                        }
                )
                .ignoresSafeArea()
                .accessibilityHidden(true)
            
            TouchStatsView(progress: grid.progress, isComplete: grid.isComplete) {
                grid.reset()
            } close: {
                dismiss()
            }
            .opacity(isTouching ? 0.3 : 1)
            .animation(.default, value: isTouching)
        }
        // The system close button would cover some of the squares
        .toolbar(.hidden, for: .navigationBar)
        .sensoryFeedback(.success, trigger: grid.isComplete) { _, isComplete in
            isComplete
        }
    }
}

#Preview {
    TouchTestView()
        .darkSchemePreferred()
}
