import SwiftUI

struct NetworkAddressSection: View {
    @Environment(NetworkVM.self) private var network
    @Environment(ConnectivityVM.self) private var connectivity
    
    var body: some View {
        Section {
            LabeledContent("Public IP address", value: network.publicIP)
                .focusableRow()
            
            LabeledContent("Local IP address", value: network.wifi.ipv4)
                .focusableRow()
            
            if !network.wifi.ipv6.isEmpty {
                LabeledContent("IPv6 address", value: network.wifi.ipv6.joined(separator: "\n"))
                    .focusableRow()
            }
            
            LabeledContent("Broadcast address", value: network.wifi.broadcast)
                .focusableRow()
            
            if let router = network.router {
                LabeledContent("Router", value: router)
                    .focusableRow()
            }
            
            LabeledContent("Subnet mask", value: network.wifi.subnetMask)
                .focusableRow()
            
            if !connectivity.dnsServers.isEmpty {
                LabeledContent("DNS servers", value: connectivity.dnsServers.joined(separator: "\n"))
                    .focusableRow()
            }
        }
    }
}

#Preview {
    List {
        NetworkAddressSection()
    }
    .environment(NetworkVM())
    .environment(ConnectivityVM())
    .darkSchemePreferred()
}
