import SwiftUI

struct SystemSpecs: View {
    @Environment(SystemVM.self) private var vm
#if os(iOS) || os(tvOS)
    private let expansion: HomeTileExpansion
    
    init(_ expansion: HomeTileExpansion = HomeTileExpansion()) {
        self.expansion = expansion
    }
#else
    @Environment(SoftwareUpdateVM.self) private var softwareUpdate
#endif
    
    var body: some View {
        List {
            Section {
#if os(iOS) || os(tvOS)
                HomeTileRow(expansion) {
                    HomeSystemTile(isNameHidden: expansion.isNameHidden)
                }
#else
                LabeledContent("Operating system") {
                    SystemVersionText(SystemVM.operatingSystem, update: softwareUpdate.update?.title)
                }
                
                LabeledContent("Build", value: SystemVM.buildNumber)
#endif
            }
            
            Section {
                AppleIntelligenceSupport()
                    .focusableRow()
                
                FoundationModelsSupport()
                    .focusableRow()
                
                PrivateCloudComputeSupport()
                    .focusableRow()
            }
            
            Section("Current session") {
                LabeledContent("Active time", value: vm.systemActiveTime)
                    .animation(.default, value: vm.systemActiveTime)
                    .focusableRow()
                
                LabeledContent("System uptime", value: vm.systemUptime)
                    .animation(.default, value: vm.systemUptime)
                    .focusableRow()
            }
            .monospacedDigit()
            .numericTransition()
            
            Section {
                NavigationLink {
                    Timezone()
                } label: {
                    LabeledContent("Time zone", value: SystemVM.timeZone ?? "-")
                }
                
                NavigationLink {
                    LocaleList()
                } label: {
                    LabeledContent("Locale", value: vm.lang)
                }
                
                NavigationLink {
                    FontList()
                } label: {
                    LabeledContent("System fonts", value: vm.fontCount)
                }
            }
        }
        .navigationTitle("System")
        .task {
            while !Task.isCancelled {
                vm.fetchSystemActiveTime()
                vm.fetchSystemUptime()
                
                do {
                    try await Task.sleep(for: .seconds(1))
                } catch {
                    break
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SystemSpecs()
    }
    .environment(SystemVM())
    .environment(SoftwareUpdateVM())
    .darkSchemePreferred()
}
