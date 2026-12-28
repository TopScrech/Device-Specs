import SwiftUI

struct AccessibilitySpecs: View {
    @State private var vm = AccessibilityVM()
    
    var body: some View {
        Group {
#if os(tvOS)
            AccessibilityCards()
#else
            AccessibilityList()
                .navigationTitle("Accessibility")
#endif
        }
        .environment(vm)
        .animation(.default, value: vm.enabledCount)
        .scrollIndicators(.never)
        .task {
            for await _ in NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification) {
                vm.refresh()
            }
        }
    }
}

#Preview {
    NavigationStack {
        AccessibilitySpecs()
    }
    .darkSchemePreferred()
}
