import ScrechKit

struct CameraSwitchButton: View {
    @Environment(CameraTestVM.self) private var vm
    
    @State private var turns = 0
    
    var body: some View {
        Button {
            turns += 1
            
            Task {
                await vm.switchSide()
            }
        } label: {
            Image(systemName: "arrow.triangle.2.circlepath")
                .title2()
                .foregroundStyle(.white)
                .rotationEffect(.degrees(Double(turns) * -180))
                .animation(.easeInOut(duration: 0.4), value: turns)
                .modifier(CameraRoundBackground(size: 52))
        }
        .buttonStyle(.plain)
        .disabled(vm.isCapturing)
        .opacity(vm.canSwitchSide ? 1 : 0)
        .accessibilityHidden(!vm.canSwitchSide)
        .accessibilityLabel("Switch Camera")
    }
}
