import ScrechKit

/// Way from the network of the device to the server, with the latency between them
struct SpeedTestRouteCard: View {
    let connection: SpeedTestConnection?
    let server: String?
    let latency: Double?
    let isMeasuringLatency: Bool
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                SpeedTestRouteIcon(connection?.type.icon ?? "network", isActive: connection != nil)
                
                SpeedTestRouteLine()
                
                VStack(spacing: 0) {
                    Text("Latency")
                        .caption()
                        .secondary()
                    
                    // Hidden while measuring to keep its height
                    SpeedTestValueView(latency, unit: "ms")
                        .headline()
                        .opacity(isMeasuringLatency ? 0 : 1)
                        .overlay {
                            if isMeasuringLatency {
                                ProgressView()
                                    .controlSize(.small)
                            }
                        }
                }
                .fixedSize()
                
                SpeedTestRouteLine()
                
                SpeedTestRouteIcon("server.rack", isActive: server != nil)
            }
            
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    // The type takes the place of the name if it's unknown
                    if let connection, let name = connection.name {
                        Text(name)
                            .headline()
                        
                        connection.type.title
                            .caption()
                            .secondary()
                    } else {
                        (connection?.type.title ?? Text(verbatim: "-"))
                            .headline()
                        
                        Text("Network")
                            .caption()
                            .secondary()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(alignment: .trailing, spacing: 0) {
                    Text(server ?? "-")
                        .headline()
                    
                    Text("Server")
                        .caption()
                        .secondary()
                }
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .lineLimit(2)
            .minimumScaleFactor(0.7)
        }
        .homeCard()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack {
        SpeedTestRouteCard(
            connection: SpeedTestConnection(type: .wifi, name: "Home Wi-Fi"),
            server: "Amsterdam (AMS)",
            latency: 7,
            isMeasuringLatency: false
        )
        
        SpeedTestRouteCard(
            connection: SpeedTestConnection(type: .cellular, name: "5G"),
            server: nil,
            latency: nil,
            isMeasuringLatency: true
        )
        
        SpeedTestRouteCard(
            connection: SpeedTestConnection(type: .wifi, name: nil),
            server: nil,
            latency: nil,
            isMeasuringLatency: false
        )
        
        SpeedTestRouteCard(
            connection: SpeedTestConnection(type: .wifi, name: "Neighbors-Guest-Network-5GHz"),
            server: "Ho Chi Minh City (SGN)",
            latency: 214,
            isMeasuringLatency: false
        )
    }
    .fixedSize(horizontal: false, vertical: true)
    .padding()
    .background(Color(.systemGroupedBackground))
    .darkSchemePreferred()
}
