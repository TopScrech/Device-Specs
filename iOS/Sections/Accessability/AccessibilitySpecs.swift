import SwiftUI

struct AccessibilitySpecs: View {
    @State private var vm = AccessibilityVM()
    
    var body: some View {
        List {
            Section {
                AccessibilitySummary(enabledCount: vm.enabledCount, totalCount: vm.params.count)
            }
            
            ForEach(vm.groups) { group in
                Section {
                    ForEach(group.params) {
                        AccessibilityItem($0)
                    }
                } header: {
                    Text(group.title)
                }
            }
        }
        .navigationTitle("Accessibility")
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
