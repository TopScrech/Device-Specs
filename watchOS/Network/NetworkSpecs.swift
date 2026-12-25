import SwiftUI

struct NetworkSpecs: View {
    @State private var network = NetworkVM()
    @State private var connectivity = ConnectivityVM()
    
    var body: some View {
        List {
            LabeledContent("Wi-Fi version", value: NetworkVM.wifiVersion)

            LabeledContent("Public IP address", value: network.publicIP)
            LabeledContent("Local IP address", value: network.localIP)
            LabeledContent("Broadcast address", value: network.broadcastAddress)
            
            if let router = network.router {
                LabeledContent("Router", value: router)
            }
            
            LabeledContent("Subnet mask", value: network.subnetMask)
            
            Section {
                LabeledContent("Network type", value: connectivity.type)
            }
        }
        .navigationTitle("Network")
        .refreshableTask {
            await network.getIPAddresses()
        }
    }
}

#Preview {
    NavigationStack {
        NetworkSpecs()
    }
    .darkSchemePreferred()
}
