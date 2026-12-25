import ScrechKit

@available(iOS 18, *)
struct TouchTestView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var vm = TouchVM()
    
    /// Resets even if the system cancels the gesture, unlike `onEnded`
    @GestureState private var isTouching = false
    
    var body: some View {
        ZStack {
            TouchGridCanvas(grid: vm.grid, touches: vm.touchLocations)
                .contentShape(.rect)
                .onGeometryChange(for: CGSize.self) {
                    $0.size
                } action: {
                    vm.resize(to: $0)
                }
                .gesture(
                    SpatialEventGesture()
                        .updating($isTouching) { _, state, _ in
                            state = true
                        }
                        .onChanged {
                            vm.handle($0)
                        }
                )
                .ignoresSafeArea()
                .accessibilityHidden(true)
            
            VStack {
                TouchStatsView(
                    progress: vm.grid.progress,
                    isComplete: vm.grid.isComplete
                )
                .allowsHitTesting(false)
                
                HStack {
                    Button("Reset", systemImage: "arrow.counterclockwise") {
                        vm.reset()
                    }
                    
                    Button("Close", systemImage: "xmark") {
                        dismiss()
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.top)
                // Lets other fingers reach the squares below
                .allowsHitTesting(!isTouching)
            }
            .padding()
            .background {
                RoundedRectangle(cornerRadius: 24)
                    .fill(.regularMaterial)
                    .allowsHitTesting(false)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 360)
            .padding()
            .opacity(isTouching ? 0.6 : 1)
            .animation(.default, value: isTouching)
        }
        .statusBarHidden()
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .all)
        .sensoryFeedback(.success, trigger: vm.grid.isComplete) { _, isComplete in
            isComplete
        }
        .onChange(of: isTouching) {
            if !isTouching {
                vm.endTouches()
            }
        }
    }
}

@available(iOS 18, *)
#Preview {
    TouchTestView()
        .darkSchemePreferred()
}
