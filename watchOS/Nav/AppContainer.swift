import SwiftUI

struct AppContainer: View {
    var body: some View {
        NavigationStack {
            HomeView()
        }
#if os(visionOS)
        .modifier(VisionIntroPresenter())
#endif
    }
}
