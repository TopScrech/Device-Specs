import ScrechKit

struct CameraShutterButton: View {
    let action: () -> Void
    
    var body: some View {
        Button("Take photo", action: action)
            .buttonStyle(CameraShutterButtonStyle())
    }
}

#Preview {
    CameraShutterButton {}
        .darkSchemePreferred()
}
