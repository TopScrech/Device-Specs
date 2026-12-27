import ScrechKit

struct CameraTest: View {
    @State private var vm = CameraTestVM()
    @State private var topSafeArea = 0.0
    
    /// Same as the horizontal padding, which keeps round buttons inside the rounded corners of the display
    private let minTopInset = 16.0
    
    var body: some View {
        @Bindable var vm = vm
        
        VStack(spacing: 0) {
            CameraTopBar()
                // Stays available when the photo is zoomed in
                .zIndex(1)
            
            switch vm.phase {
            case .loading, .ready:
                ZStack {
                    // Stays alive under the photo, so the next one can be taken right away
                    CameraCaptureView()
                        .opacity(vm.isPhotoPresented ? 0 : 1)
                        .disabled(vm.isPhotoPresented)
                        .accessibilityHidden(vm.isPhotoPresented)
                    
                    if vm.isPhotoPresented, let photo = vm.photo {
                        CameraPhotoView(photo: photo)
                    }
                }
                
            case .denied:
                ContentUnavailableView {
                    Label("Camera access is denied", systemImage: "camera")
                } description: {
                    Text("Allow camera access in Settings to run this test")
                } actions: {
                    Button("Go to Settings") {
                        openSettings()
                    }
                    .buttonStyle(.borderedProminent)
                }
                
            case .unavailable:
                ContentUnavailableView("No cameras found", systemImage: "camera")
                
            case .failed:
                ContentUnavailableView("The camera test failed", systemImage: "exclamationmark.triangle")
            }
        }
        // The unfolded iPhone Duo and landscape have little or no safe area at the top
        .padding(.top, max(minTopInset - topSafeArea, 0))
        .onGeometryChange(for: Double.self) {
            $0.safeAreaInsets.top
        } action: {
            topSafeArea = $0
        }
        .background(.black)
        .statusBarHidden()
        .preferredColorScheme(.dark)
        .environment(vm)
        .alert("The camera test failed", isPresented: $vm.isCaptureFailed) {}
        .task {
            await vm.start()
        }
        .task {
            await vm.observeErrors()
        }
        .onDisappear {
            vm.stop()
        }
    }
}

#Preview {
    CameraTest()
        .darkSchemePreferred()
}
