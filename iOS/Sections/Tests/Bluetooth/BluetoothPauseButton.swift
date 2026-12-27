import SwiftUI

struct BluetoothPauseButton: View {
    @Environment(BluetoothScanVM.self) private var vm
    
    var body: some View {
        Button(
            vm.isPaused ? "Resume" : "Pause",
            systemImage: vm.isPaused ? "play.fill" : "pause.fill"
        ) {
            vm.togglePause()
        }
    }
}
