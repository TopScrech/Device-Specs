import ScrechKit

struct SettingsView: View {
    @ObservedObject private var store = ValueStore.shared
    
    var body: some View {
        List {
            Toggle("Check for beta software", systemImage: "arrow.down.circle", isOn: $store.checkBetaSoftware)
                .labelStyle(.centered)
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
    .darkSchemePreferred()
}
