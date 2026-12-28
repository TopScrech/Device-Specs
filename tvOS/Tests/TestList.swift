import SwiftUI

struct TestList: View {
    @State private var isSpeedTestPresented = false
    
    var body: some View {
        List {
            ColorTestList()
            
            Section {
                SpeedTestLink(isPresented: $isSpeedTestPresented)
                
                NavigationLink {
                    SpeakerTestView()
                } label: {
                    Label("Speakers", systemImage: "speaker.wave.2")
                }
                
                NavigationLink {
                    BluetoothTestView()
                } label: {
                    Label("Bluetooth", systemImage: "antenna.radiowaves.left.and.right")
                }
            }
        }
        .labelStyle(.list)
        .navigationTitle("Tests")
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
