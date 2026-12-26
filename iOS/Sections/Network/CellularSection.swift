import SwiftUI

struct CellularSection: View {
    let services: [CellularService]
    let dataService: CellularService?
    
    var body: some View {
        if !services.isEmpty {
            Section("Cellular") {
                if services.count == 1, let service = services.first {
                    LabeledContent("Network", value: service.technology)
                } else {
                    ForEach(services) {
                        LabeledContent("SIM \($0.number)", value: $0.technology)
                    }
                    
                    if let dataService {
                        LabeledContent("Cellular data") {
                            Text("SIM \(dataService.number)")
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    let services = [
        CellularService(id: "1", number: 1, technology: "5G NSA"),
        CellularService(id: "2", number: 2, technology: "LTE")
    ]
    
    List {
        CellularSection(services: services, dataService: services.first)
    }
    .darkSchemePreferred()
}
