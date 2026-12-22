import ScrechKit

struct DebugSettings: View {
    @ObservedObject private var store = ValueStore.shared
    
    private let versionAndBuild = "v\(Bundle.version ?? "-") (B\(Bundle.build ?? "-"))"
    
    var body: some View {
        List {
            Section {
                LabeledContent(String("Version"), value: versionAndBuild)
            }
            
            Section {
                // The Home view closes the settings, so the intro ends on it
                Button(String("Replay intro"), systemImage: "play") {
                    store.introCompleted = false
                }
            }
        }
        .navigationTitle(String("Debug settings"))
        .foregroundStyle(.foreground)
    }
}

#Preview {
    NavigationStack {
        DebugSettings()
    }
}
