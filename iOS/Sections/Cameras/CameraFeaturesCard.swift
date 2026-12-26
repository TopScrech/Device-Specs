import ScrechKit

/// Camera hardware support of the whole device
struct CameraFeaturesCard: View {
    var body: some View {
        VStack(spacing: 12) {
            LabeledContent {
                Text(CameraVM.hasAppleReferenceImage.yesOrNo())
            } label: {
                Label("Apple Reference Image", image: "custom.reference.image.fill")
            }
            
            Divider()
            
            LabeledContent {
                Text(CameraVM.hasLidar.yesOrNo())
            } label: {
                Label("LiDAR", systemImage: "app.background.dotted")
            }
        }
        .labelStyle(CameraFeatureLabelStyle())
        .homeCard()
    }
}

#Preview {
    CameraFeaturesCard()
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .darkSchemePreferred()
}
