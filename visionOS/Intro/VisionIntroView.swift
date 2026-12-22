import ScrechKit

struct VisionIntroView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.physicalMetrics) private var metrics
    
    let onFinish: () -> Void
    
    @State private var vm = VisionIntroVM()
    
    /// Window the drawing is designed for, in metres
    private static let designSize = CGSize(width: 0.94, height: 0.53)
    
    var body: some View {
        ZStack {
            VisionIntroBackdropView()
            
            VisionIntroRealityView()
                .accessibilityElement()
                .accessibilityLabel(vm.callouts.map { "\($0.caption) \($0.value)" }.joined(separator: ", "))
            
            VStack {
                Text(vm.deviceName)
                    .title(.bold)
                    .foregroundStyle(.white)
                    .opacity(vm.hasStarted && !vm.isLeaving ? 1 : 0)
                
                Spacer()
                
                VisionIntroContinueButton(action: finish)
                    .opacity(vm.isReady && !vm.isLeaving ? 1 : 0)
                    .disabled(!vm.isReady || vm.isLeaving)
            }
            .animation(.smooth(duration: 0.5), value: vm.isReady)
            .animation(.smooth(duration: 0.4), value: vm.isLeaving)
            .animation(.smooth(duration: 0.9), value: vm.hasStarted)
            .padding(32)
        }
        .onGeometryChange(for: CGSize.self) {
            $0.size
        } action: {
            let width = metrics.convert($0.width, to: .meters)
            let height = metrics.convert($0.height, to: .meters)
            
            vm.fit = min(width / Self.designSize.width, height / Self.designSize.height)
        }
        .environment(vm)
        .accessibilityAddTraits(.isModal)
        .task {
            if reduceMotion {
                vm.skipMovement()
            }
            
#if DEBUG
            // Plays the whole intro without a tap, used to record it in the simulator
            if ProcessInfo.processInfo.arguments.contains("-visionIntroAutoContinue") {
                while !vm.isReady {
                    try? await Task.sleep(for: .seconds(0.1))
                }
                
                try? await Task.sleep(for: .seconds(1.2))
                finish()
            }
#endif
        }
    }
    
    private func finish() {
        guard !reduceMotion else {
            onFinish()
            return
        }
        
        vm.leave(onFinish: onFinish)
    }
}

#Preview {
    VisionIntroView {}
}
