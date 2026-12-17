import SwiftUI

@main
struct DeviceSpecsApp: App {
    @StateObject private var store = ValueStore.shared
    
    var body: some Scene {
        WindowGroup {
            AppContainer()
                .task {
                    await store.observeStorefront()
                }
        }
    }
}
