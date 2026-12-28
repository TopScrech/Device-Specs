import SwiftUI

struct HomeSystemCard: View {
    @Environment(SystemVM.self) private var system
    
    var body: some View {
        HomeSummaryCard(
            "System",
            value: SystemVM.operatingSystem,
            detail: Text("\(Text("Build")) \(SystemVM.buildNumber)"),
            icon: "apple.terminal"
        ) {
            SystemSpecs()
                .environment(system)
        }
    }
}
