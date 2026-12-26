import Foundation
import CoreTelephony

@Observable
final class CellularVM: NSObject, CTTelephonyNetworkInfoDelegate {
    @ObservationIgnored private var networkInfo: CTTelephonyNetworkInfo?
    
    private(set) var services: [CellularService] = []
    private(set) var dataService: CellularService?
    
    /// Updates the values until the task is cancelled
    func monitor() async {
        let networkInfo = CTTelephonyNetworkInfo()
        networkInfo.delegate = self
        self.networkInfo = networkInfo
        
        update()
        
        for await _ in NotificationCenter.default.notifications(named: .CTServiceRadioAccessTechnologyDidChange) {
            update()
        }
    }
    
    /// Called on a background queue
    nonisolated func dataServiceIdentifierDidChange(_ identifier: String) {
        Task { @MainActor in
            update()
        }
    }
    
    private func update() {
        let technologies = networkInfo?.serviceCurrentRadioAccessTechnology ?? [:]
        
        // SIM names are not available, so SIMs are numbered by their identifiers
        services = technologies
            .sorted { $0.key < $1.key }
            .enumerated()
            .map {
                CellularService(id: $1.key, number: $0 + 1, technology: technologyText($1.value))
            }
        
        let dataServiceID = networkInfo?.dataServiceIdentifier
        dataService = services.first { $0.id == dataServiceID }
    }
    
    private func technologyText(_ technology: String) -> String {
        switch technology {
        case CTRadioAccessTechnologyNR: "5G"
        case CTRadioAccessTechnologyNRNSA: "5G NSA"
        case CTRadioAccessTechnologyLTE: "LTE"
        case CTRadioAccessTechnologyWCDMA: "WCDMA"
        case CTRadioAccessTechnologyHSDPA: "HSDPA"
        case CTRadioAccessTechnologyHSUPA: "HSUPA"
        case CTRadioAccessTechnologyEdge: "EDGE"
        case CTRadioAccessTechnologyGPRS: "GPRS"
        case CTRadioAccessTechnologyCDMA1x: "CDMA 1x"
        case CTRadioAccessTechnologyCDMAEVDORev0: "EV-DO Rev. 0"
        case CTRadioAccessTechnologyCDMAEVDORevA: "EV-DO Rev. A"
        case CTRadioAccessTechnologyCDMAEVDORevB: "EV-DO Rev. B"
        case CTRadioAccessTechnologyeHRPD: "eHRPD"
        default: "Unknown"
        }
    }
}
