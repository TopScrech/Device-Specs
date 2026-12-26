import SwiftUI

struct NetworkSpecs: View {
    @State private var network = NetworkVM()
    @State private var connectivity = ConnectivityVM()
    
    var body: some View {
        List {
            LabeledContent("Public IP address", value: network.publicIP)
            LabeledContent("Local IP address", value: network.wifi.ipv4)
            
            if !network.wifi.ipv6.isEmpty {
                LabeledContent("IPv6 address", value: network.wifi.ipv6.joined(separator: "\n"))
            }
            
            LabeledContent("Broadcast address", value: network.wifi.broadcast)
            
            if let router = network.router {
                LabeledContent("Router", value: router)
            }
            
            LabeledContent("Subnet mask", value: network.wifi.subnetMask)
            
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
