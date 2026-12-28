import SwiftUI

struct TestList: View {
    @State private var isSpeedTestPresented = false
    
    var body: some View {
        ScrollView {
            TestGrid {
                AuthTestCard()
                
                NavigationLink {
                    BluetoothTestView()
                } label: {
                    TestLabel("Bluetooth", icon: "antenna.radiowaves.left.and.right")
                }
                
                SpeedTestCard(isPresented: $isSpeedTestPresented)
                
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
            }
            .buttonStyle(.plain)
            .padding(.horizontal)
            .padding(.bottom)
        }
        .navigationTitle("Tests")
        .scrollIndicators(.never)
        // Lazy containers can't declare destinations, so it stays outside the grid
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
