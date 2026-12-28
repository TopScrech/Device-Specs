import SwiftUI

struct HomeNetworkCard: View {
    @Environment(ConnectivityVM.self) private var connectivity
    
    var body: some View {
        // The empty detail keeps the value in line with the one of the display card
        HomeViewCard("Network", value: connectivity.type, detail: Text(verbatim: "")) {
            NetworkSpecs()
                .environment(connectivity)
        }
    }
}
