import SwiftUI

/// Accessibility specs for platforms without cards
struct AccessibilityList: View {
    @Environment(AccessibilityVM.self) private var vm
    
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
    }
}

#Preview {
    NavigationStack {
        AccessibilityList()
    }
    .environment(AccessibilityVM())
    .darkSchemePreferred()
}
