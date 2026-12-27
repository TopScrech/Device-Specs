import ScrechKit

struct TestList: View {
    @Environment(NavState.self) private var nav
    
    @State private var isCameraTestPresented = false
    @State private var isTouchTestPresented = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ColorSwatchesCard()
                
                TestGrid {
                    AuthTestCard()
                    
                    NavigationLink {
                        NFCTestView()
                    } label: {
                        TestLabel(
                            "NFC",
                            icon: "wave.3.right",
                            detail: NFCTestVM.isSupported ? nil : "Unsupported"
                        )
                    }
                    .disabled(!NFCTestVM.isSupported)
                    
                    NavigationLink {
                        BluetoothTestView()
                    } label: {
                        TestLabel("Bluetooth", icon: "antenna.radiowaves.left.and.right")
                    }
                    
                    SpeedTestCard()
                    
                    if #available(iOS 18, *) {
                        Button {
                            isTouchTestPresented = true
                        } label: {
                            TestLabel("Touchscreen", icon: "hand.draw")
                        }
                        // Covers the whole screen, as a pushed page would be closed by swiping back
                        .fullScreenCover(isPresented: $isTouchTestPresented) {
                            TouchTestView()
                        }
                    }
                    
                    NavigationLink {
                        HapticTests()
                    } label: {
                        TestLabel("Haptic feedback", icon: "hand.tap")
                    }
                    
                    NavigationLink {
                        MicTestView()
                    } label: {
                        TestLabel("Microphone", icon: "mic")
                    }
                    
                    NavigationLink {
                        SpeakerTestView()
                    } label: {
                        TestLabel("Speakers", icon: "speaker.wave.2")
                    }
                    
                    Button {
                        isCameraTestPresented = true
                    } label: {
                        TestLabel("Camera", icon: "camera")
                    }
                    .fullScreenCover(isPresented: $isCameraTestPresented) {
                        CameraTest()
                    }
                    
                    TorchTest()
                    
                    Button {
                        nav.navigate(.toUwbTest)
                    } label: {
                        TestLabel(
                            "Ultra Wideband",
                            icon: "location.viewfinder",
                            detail: DeviceCapabilities.isUltraWidebandAvailable ? nil : "Unsupported"
                        )
                    }
                    .disabled(!DeviceCapabilities.isUltraWidebandAvailable)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Tests")
        .scrollIndicators(.never)
    }
}

#Preview {
    NavigationStack {
        TestList()
    }
    .darkSchemePreferred()
    .environment(NavState())
}
