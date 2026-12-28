import ScrechKit

struct TestList: View {
    @State private var isTouchTestPresented = false
    @State private var isSpeedTestPresented = false
    
    var body: some View {
        List {
            ColorTestList()
            
            Section {
                Button("Touchscreen", systemImage: "hand.draw") {
                    isTouchTestPresented = true
                }
                
                ListLink("Haptic feedback", icon: "hand.tap") {
                    HapticTests()
                }
                
                ListLink("Speakers", icon: "speaker.wave.2") {
                    SpeakerTestView()
                }
                
                ListLink("Microphone", icon: "mic") {
                    MicTestView()
                }
                
                SpeedTestLink(isPresented: $isSpeedTestPresented)
                
                ListLink("Bluetooth", icon: "antenna.radiowaves.left.and.right") {
                    BluetoothTestView()
                }
                
                ListLink("Ultra Wideband", icon: "location.viewfinder") {
                    UWBTestView()
                }
                .disabled(!DeviceCapabilities.isUltraWidebandAvailable)
                
                ListLink("Heart rate", icon: "heart") {
                    HeartRateTestView()
                }
                .disabled(!HeartRateVM.isAvailable)
                
                ListLink("Water", icon: "water.waves") {
                    WaterTestView()
                }
                .disabled(!WaterVM.isAvailable)
            }
        }
        .navigationTitle("Tests")
        // Covers the whole screen, as a pushed page would be closed by swiping back
        .fullScreenCover(isPresented: $isTouchTestPresented) {
            TouchTestView()
        }
        .navigationDestination(isPresented: $isSpeedTestPresented) {
            SpeedTestView()
        }
    }
}

#Preview {
    NavigationStack {
        TestList()
    }
    .darkSchemePreferred()
}
