import ScrechKit

struct CameraPreviewView: View {
    @Environment(CameraTestVM.self) private var vm
    
    @State private var isPortrait = true
    @State private var focusLocation: CGPoint?
    @State private var initialZoom = 1.0
    @State private var initialBias = 0.0
    
    var body: some View {
        CameraPreviewLayerView(session: vm.captureSession, device: vm.activeDevice, onEvent: handle)
            .overlay {
                if let focusLocation {
                    CameraFocusView(exposureBias: vm.exposureBias)
                        .position(focusLocation)
                        // Starts the animation again for every tap
                        .id("\(focusLocation)")
                        .transition(.opacity)
                }
            }
            .overlay {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .opacity(vm.isSwitchingLens ? 1 : 0)
                    .allowsHitTesting(false)
            }
            .overlay {
                // Blinks like a real shutter
                Color.black
                    .allowsHitTesting(false)
                    .keyframeAnimator(initialValue: 0.0, trigger: vm.captureCount) { content, opacity in
                        content
                            .opacity(opacity)
                    } keyframes: { _ in
                        KeyframeTrack {
                            MoveKeyframe(1)
                            LinearKeyframe(1, duration: 0.05)
                            LinearKeyframe(0, duration: 0.15)
                        }
                    }
            }
            .overlay(alignment: .top) {
                if vm.isFocusLocked {
                    Text(verbatim: "AE/AF LOCK")
                        .footnote(.bold)
                        .foregroundStyle(.black)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.yellow, in: .rect(cornerRadius: 6))
                        .padding()
                }
            }
            .overlay(alignment: .bottom) {
                if vm.zoomStops.count > 1 {
                    CameraZoomPicker()
                        .padding(.bottom, 12)
                }
            }
            .clipShape(.rect(cornerRadius: 24))
            .aspectRatio(isPortrait ? 3 / 4 : 4 / 3, contentMode: .fit)
            .keyframeAnimator(initialValue: 0.0, trigger: vm.sideSwitchCount) { content, angle in
                content
                    .rotation3DEffect(.degrees(angle), axis: (0, 1, 0))
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(90, duration: 0.2)
                    MoveKeyframe(-90)
                    LinearKeyframe(0, duration: 0.2)
                }
            }
            .animation(.easeOut(duration: 0.2), value: vm.isSwitchingLens)
            .animation(.easeOut(duration: 0.2), value: focusLocation)
            .task(id: [focusLocation?.x, focusLocation?.y, vm.exposureBias]) {
                try? await Task.sleep(for: .seconds(2))
                
                // Stays visible while locked
                if !Task.isCancelled, !vm.isFocusLocked {
                    focusLocation = nil
                }
            }
            .onChange(of: vm.selectedLens) {
                focusLocation = nil
            }
    }
    
    private func handle(_ event: CameraPreviewEvent) {
        switch event {
        case let .focus(location, point, isLocked):
            focusLocation = location
            vm.focus(at: point, isLocked: isLocked)
            
        case .pinchBegan:
            initialZoom = vm.zoom
            
        case let .pinchChanged(scale):
            vm.setZoom(initialZoom * scale)
            
        case .panBegan:
            initialBias = vm.exposureBias
            
        case let .panChanged(offset):
            // Works only after focusing, as in the Camera app
            if focusLocation != nil {
                vm.setExposureBias(initialBias - offset / 100)
            }
            
        case let .rotated(isPortrait):
            self.isPortrait = isPortrait
        }
    }
}
