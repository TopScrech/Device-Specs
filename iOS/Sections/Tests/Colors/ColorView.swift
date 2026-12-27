import SwiftUI

struct ColorView: View {
#if os(iOS)
    @Environment(NavState.self) private var nav: NavState?
    @Environment(\.scenePhase) private var scenePhase
    @State private var id = UUID()
#endif
    
    private let color: Color
    
    init(_ color: Color) {
        self.color = color
    }
    
    var body: some View {
        color
            .ignoresSafeArea()
#if os(iOS)
            .onAppear {
                nav?.hideStatusBar(for: id)
                BrightnessLock.shared.lock(for: id)
            }
            .onDisappear {
                nav?.showStatusBar(for: id)
                BrightnessLock.shared.unlock(for: id)
            }
            .onChange(of: scenePhase) {
                if scenePhase == .active {
                    BrightnessLock.shared.resume()
                } else {
                    BrightnessLock.shared.pause()
                }
            }
            .task {
                for await _ in NotificationCenter.default.notifications(named: UIScreen.brightnessDidChangeNotification) {
                    BrightnessLock.shared.enforce()
                }
            }
#endif
    }
}

#Preview {
    ColorView(.red)
        .darkSchemePreferred()
}
