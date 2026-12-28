import SwiftUI

struct NetworkSpecs: View {
    @State private var network = NetworkVM()
    @Environment(ConnectivityVM.self) private var connectivity
    
    var body: some View {
        List {
            NetworkAddressSection()
            
            NetworkConnectionSection()
        }
        .environment(network)
        .navigationTitle("Network")
        // There is no pull to refresh on tvOS, so the addresses follow the connection
        .task(id: connectivity.type) {
            await network.getIPAddresses()
        }
    }
}

#Preview {
    NavigationStack {
        NetworkSpecs()
    }
    .environment(ConnectivityVM())
    .darkSchemePreferred()
}
