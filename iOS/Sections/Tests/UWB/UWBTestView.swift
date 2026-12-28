import ScrechKit
import TipKit

struct UWBTestView: View {
    @Environment(\.displayScale) private var displayScale
    
    @State private var vm = NearbyVM()
    @State private var watch = WatchRangingVM()
    @State private var size = CGSize.zero
    @State private var hingeAngle: Angle?
    
    /// Another iPhone takes over, as its direction can be found too
    private var watchDistance: Double? {
        vm.peerDistance == nil ? watch.distance : nil
    }
    
    var body: some View {
        @Bindable var binding = vm
        
        VStack(spacing: 20) {
            if vm.distance.isEmpty, watch.distance == nil {
                TipView(UWBShareTip())
                    .tipViewStyle(UWBShareTipViewStyle())
            }
            
            if let watchDistance {
                Group {
                    WatchRangingView(distance: watchDistance)
                    
                    Text(verbatim: "Apple Watch")
                        .secondary()
                }
                .transition(.opacity)
            } else {
                Text(vm.distance)
                    .monospacedDigit()
                    .title(.bold)
                    .animation(.easeIn, value: vm.distance)
                    .numericTransition()
                
                if !vm.status.isEmpty {
                    Text(vm.status)
                        .secondary()
                }
                
                UWBSceneView(
                    peerName: vm.connectedDeviceName,
                    distance: vm.peerDistance,
                    direction: vm.peerDirection,
                    isDirectionReliable: vm.isDirectionReliable,
                    range: vm.sceneRange,
                    attitude: vm.attitude,
                    ownDevice: vm.ownDevice,
                    ownBend: vm.ownShape.bend,
                    peerDevice: vm.peerDevice,
                    peerBend: vm.peerShape.bend
                )
            }
            
            if vm.peerDistance != nil && (vm.ownState != .directionFound || vm.peerState != .directionFound) {
                DirectionStatusView(
                    peerName: vm.connectedDeviceName,
                    own: vm.ownState,
                    peer: vm.peerState,
                    nextStep: vm.nextStep
                )
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.default, value: watchDistance != nil)
        .alert(vm.alertTitle, isPresented: $binding.showAlert) {
            Button("Go to Settings") {
                openSettings()
            }
            
            Button("Cancel") {}
        } message: {
            Text(vm.alertMessage)
        }
        .onGeometryChange(for: CGSize.self) {
            $0.size
        } action: {
            size = $0
            updateFold()
        }
        .onHingeAngleChange {
            hingeAngle = $0
            updateFold()
        }
        .onAppear {
            watch.start()
        }
        .onDisappear {
            vm.stop()
            watch.stop()
        }
    }
    
    private func updateFold() {
        vm.updateFold(
            IntroDevicePose(windowSize: size, scale: displayScale, orientation: .portrait, hingeAngle: hingeAngle)
        )
    }
}

#Preview {
    UWBTestView()
        .darkSchemePreferred()
}
