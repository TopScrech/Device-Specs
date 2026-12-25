import SwiftUI

struct SystemSpecs: View {
    @Environment(SystemVM.self) private var vm
#if os(iOS)
    private let isTileHidden: Bool
    private let isTileNameHidden: Bool
    private let onTileFrameChange: (CGRect) -> Void
    
    /// - Parameters:
    ///   - isTileHidden: Whether a copy of the system tile is currently shown in its place
    ///   - isTileNameHidden: Whether the system tile shows only the version
    ///   - onTileFrameChange: Reports the global frame of the system tile
    init(isTileHidden: Bool = false, isTileNameHidden: Bool = false, onTileFrameChange: @escaping (CGRect) -> Void = { _ in }) {
        self.isTileHidden = isTileHidden
        self.isTileNameHidden = isTileNameHidden
        self.onTileFrameChange = onTileFrameChange
    }
#endif
    
    var body: some View {
        List {
            Section {
#if os(iOS)
                HomeSystemTile(isNameHidden: isTileNameHidden)
                    .opacity(isTileHidden ? 0 : 1)
                    .onGeometryChange(for: CGRect.self) {
                        $0.frame(in: .global)
                    } action: {
                        onTileFrameChange($0)
                    }
                    .accessibilityElement(children: .combine)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
#else
                LabeledContent("Operating system", value: SystemVM.operatingSystem)
                LabeledContent("Build", value: SystemVM.buildNumber)
#endif
            }
            
            Section {
                AppleIntelligenceSupport()
                FoundationModelsSupport()
                PrivateCloudComputeSupport()
            }
            
            Section("Current session") {
                LabeledContent("Active time", value: vm.systemActiveTime)
                    .animation(.default, value: vm.systemActiveTime)
                
                LabeledContent("System uptime", value: vm.systemUptime)
                    .animation(.default, value: vm.systemUptime)
            }
            .monospacedDigit()
            .numericTransition()
            
            Section {
                LabeledContent("Multitasking", value: vm.multitaskingSupported.yesOrNo())
                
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
#if os(iOS)
    .environment(SoftwareUpdateVM())
#endif
    .darkSchemePreferred()
}
