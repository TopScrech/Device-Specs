import SwiftUI

struct NetworkConnectionSection: View {
    @Environment(ConnectivityVM.self) private var connectivity
    
    var body: some View {
        Section {
            LabeledContent("Network type", value: connectivity.type)
                .focusableRow()
            
            if let pathStatus = connectivity.pathStatus {
                LabeledContent("Status", value: pathStatus)
                    .focusableRow()
                
                if let pathUnsatisfiedReason = connectivity.pathUnsatisfiedReason {
                    LabeledContent("Unsatisfied reason", value: pathUnsatisfiedReason)
                        .focusableRow()
                }
                
                if let linkQuality = connectivity.linkQuality {
                    LabeledContent("Link quality", value: linkQuality)
                        .focusableRow()
                }
                
                LabeledContent("IPv4 support", value: connectivity.supportsIPv4.yesOrNo())
                    .focusableRow()
                
                LabeledContent("IPv6 support", value: connectivity.supportsIPv6.yesOrNo())
                    .focusableRow()
                
                LabeledContent("DNS support", value: connectivity.supportsDNS.yesOrNo())
                    .focusableRow()
                
                LabeledContent("Low Data Mode", value: connectivity.lowDataMode.yesOrNo())
                    .focusableRow()
                
                LabeledContent("Expensive connection", value: connectivity.isExpensive.yesOrNo())
                    .focusableRow()
                
                LabeledContent("VPN detected", value: connectivity.isVPNDetected.yesOrNo())
                    .focusableRow()
            } else {
                Text("Waiting for network path")
                    .secondary()
                    .focusableRow()
            }
        }
    }
}

#Preview {
    List {
        NetworkConnectionSection()
    }
    .environment(ConnectivityVM())
    .darkSchemePreferred()
}
