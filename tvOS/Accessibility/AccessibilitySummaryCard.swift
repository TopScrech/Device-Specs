import SwiftUI

struct AccessibilitySummaryCard: View {
    @Environment(AccessibilityVM.self) private var vm
    @FocusState private var isFocused: Bool
    
    var body: some View {
        AccessibilitySummary(enabledCount: vm.enabledCount, totalCount: vm.params.count)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(HomeCardMetrics.padding)
            .homeFocusSurface(isFocused)
            // Takes the focus, so that the page scrolls back to the top
            .focusable()
            .focused($isFocused)
    }
}

#Preview {
    AccessibilitySummaryCard()
        .environment(AccessibilityVM())
        .darkSchemePreferred()
}
