import ScrechKit

struct SettingsView: View {
    @EnvironmentObject private var store: ValueStore
    
    let githubURL = URL(string: "https://github.com/TopScrech/Device-Specs")!
    
    var body: some View {
        List {
            Section {
#if canImport(Appearance)
                AppearanceSettings()
#endif
                Button("Change language", systemImage: "globe") {
                    openSettings()
                }
                .foregroundStyle(.foreground)
            }
            
            AppIconSettings()
            
            Section {
                Toggle("Check for beta software", systemImage: "arrow.down.circle", isOn: $store.checkBetaSoftware)
                    .foregroundStyle(.foreground)
            }
            
            Section {
                Link(destination: githubURL) {
                    HStack {
                        Image(.gitHub)
                            .resizable()
                            .frame(20)
                            .padding(-1)
                            .background(.white, in: .circle)
                        
                        Text("GitHub")
                    }
                }
                .tint(.primary)
            } footer: {
                Text("Issue reports, feature requests & contributions are always welcome!")
            }
            
            Section {
                PrivacyPolicyButton()
            }
        }
        .navigationTitle("Settings")
        .toolbar {
            NavigationLink(value: NavDestinations.toDebugSettings) {
                Label(String("Debug settings"), systemImage: "hammer.fill")
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .withNavDestinations()
    }
    .environmentObject(ValueStore())
    .darkSchemePreferred()
}
