import SwiftUI

struct CameraFlashMenu: View {
    @Environment(CameraTestVM.self) private var vm
    
    var body: some View {
        @Bindable var vm = vm
        
        Menu {
            Picker("Flash", selection: $vm.flashMode) {
                ForEach(CameraFlashMode.allCases) {
                    Label($0.title, systemImage: $0.icon)
                        .tag($0)
                }
            }
        } label: {
            Image(systemName: vm.flashMode.icon)
                .foregroundStyle(vm.flashMode == .on ? .yellow : .white)
                .contentTransition(.symbolEffect(.replace))
                .modifier(CameraRoundBackground())
        }
        .accessibilityLabel("Flash")
        .accessibilityValue(Text(vm.flashMode.title))
    }
}
