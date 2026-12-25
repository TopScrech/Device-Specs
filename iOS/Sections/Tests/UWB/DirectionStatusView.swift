import ScrechKit

/// Shows which of the iPhones still has to do something to find the direction
struct DirectionStatusView: View {
    let peerName: String
    let own: DirectionState
    let peer: DirectionState
    let nextStep: LocalizedStringResource?
    
    var body: some View {
        VStack(spacing: 12) {
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                DirectionStatusRow(name: Text("This iPhone"), state: own)
                DirectionStatusRow(name: Text(verbatim: peerName), state: peer)
            }
            
            if let nextStep {
                Text(nextStep)
                    .multilineTextAlignment(.center)
                    .secondary()
            }
        }
        .footnote()
        .animation(.default, value: own)
        .animation(.default, value: peer)
    }
}

#Preview {
    DirectionStatusView(
        peerName: "iPhone Duo",
        own: .cameraReady,
        peer: .cameraStarting,
        nextStep: nil
    )
}
