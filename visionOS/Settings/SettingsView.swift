import ScrechKit

struct SettingsView: View {
    @ObservedObject private var store = ValueStore.shared
    
    private let githubURL = URL(string: "https://github.com/TopScrech/Device-Specs")!
    
    var body: some View {
        List {
            Section {
                Button("Change language", systemImage: "globe") {
                    openSettings()
                }
            }
            
            Section {
                Toggle("Check for beta software", systemImage: "arrow.down.circle", isOn: $store.checkBetaSoftware)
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
            } footer: {
                Text("Issue reports, feature requests & contributions are always welcome!")
            }
            
            Section {
                PrivacyPolicyButton()
            }
        }
        .navigationTitle("Settings")
        .foregroundStyle(.foreground)
        .ornamentDismissButton()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    DebugSettings()
                } label: {
                    Label(String("Debug settings"), systemImage: "hammer.fill")
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
