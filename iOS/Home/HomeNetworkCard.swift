import SwiftUI

struct HomeNetworkCard: View {
    @Environment(ConnectivityVM.self) private var connectivity
    
    private var networkType: String {
        connectivity.type.replacing("\n", with: " + ")
    }
    
    private var networkDetail: String {
        connectivity.ssid ?? connectivity.linkQuality ?? connectivity.pathStatus ?? ""
    }
    
    var body: some View {
        HomeViewCard("Network", value: networkType, detail: Text(verbatim: networkDetail)) {
            NetworkSpecs()
                .environment(connectivity)
        }
    }
}
