import ScrechKit

struct CameraSpecs: View {
    @Environment(CameraVM.self) private var vm
    
    @State private var position = CameraPosition.back
    
    private var cameras: [Camera] {
        vm.cameras.filter {
            $0.position == position
        }
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Picker("Position", selection: $position) {
                    ForEach(CameraPosition.allCases) {
                        Text($0.title)
                    }
                }
                .pickerStyle(.segmented)
                
                if cameras.isEmpty {
                    ContentUnavailableView("No cameras found", systemImage: "camera")
                }
                
                if !cameras.isEmpty {
                    CameraBlockCard(position)
                }
                
                CameraFeaturesCard()
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 300), spacing: 12)], spacing: 12) {
                    ForEach(cameras) {
                        CameraView($0)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Camera")
        .scrollIndicators(.never)
        .onAppear {
            vm.load()
        }
    }
}

#Preview {
    NavigationStack {
        CameraSpecs()
    }
    .environment(CameraVM(cameras: Camera.mocks))
    .darkSchemePreferred()
}
