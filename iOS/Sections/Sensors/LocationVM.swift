import SwiftUI
import CoreLocation
import OSLog

@Observable
final class LocationVM: NSObject, CLLocationManagerDelegate {
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "LocationVM")
    private(set) var latitude: Double?
    private(set) var longitude: Double?
    
    // Missing until there is a valid reading, as Core Location marks invalid ones with negative values
    private(set) var trueHeading: Double?
    private(set) var magneticHeading: Double?
    private(set) var headingAccuracy: Double?
    
    private var locationManager: CLLocationManager
    private var isMonitoring = false
    
    override init() {
        locationManager = CLLocationManager()
        super.init()
        
        locationManager.delegate = self
    }
    
    func onAppear() {
        guard !isMonitoring else {
            return
        }
        
        isMonitoring = true
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        locationManager.startUpdatingHeading()
    }
    
#if os(iOS)
    /// Reports the heading of the top of a view instead of the top of the hardware
    func follow(_ view: UIView) {
        if #available(iOS 27, *) {
            locationManager.headingBody = view
        }
    }
#endif
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.first {
            let coordinate = location.coordinate
            
            latitude = coordinate.latitude
            longitude = coordinate.longitude
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let isValid = newHeading.headingAccuracy >= 0
        
        trueHeading = isValid && newHeading.trueHeading >= 0 ? newHeading.trueHeading : nil
        magneticHeading = isValid ? newHeading.magneticHeading : nil
        headingAccuracy = isValid ? newHeading.headingAccuracy : nil
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        logger.error("Failed to update location: \(error)")
    }
    
    @MainActor
    deinit {
        locationManager.stopUpdatingHeading()
        locationManager.stopUpdatingLocation()
    }
}

//func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
//    if let location = locations.first {
//        if location.horizontalAccuracy <= someThreshold {
//            // GPS is likely available and providing accurate location data
//        }
//    }
//}
