import SwiftUI
#if os(iOS)
import TipKit
#endif

@main
struct DeviceSpecsApp: App {
#if os(iOS)
    @UIApplicationDelegateAdaptor(DeviceSpecsAppDelegate.self) private var appDelegate
#endif
    
    private var nav = NavState()
    @StateObject private var store = ValueStore.shared
    
    init() {
#if canImport(MetricKit) && !os(tvOS)
        _ = MetricKitManager.shared
#endif
#if os(iOS)
        try? Tips.configure()
#endif
    }
    
    var body: some Scene {
        WindowGroup {
            AppContainer()
                .task {
                    await store.observeStorefront()
                }
        }
        .environment(nav)
        .environmentObject(store)
    }
}
