import CoreLocation
import OSLog

@Observable
final class LocationVM: NSObject {
    private(set) var latitude: Double?
    private(set) var longitude: Double?
    private(set) var isDenied = false
    
    @ObservationIgnored private let manager = CLLocationManager()
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "LocationVM")
    
    /// Asks for the location permission, so it must wait until the screen is open
    /// Setting the delegate reports the current permission, which requests the location
    func start() {
        manager.delegate = self
        manager.requestWhenInUseAuthorization()
    }
}

extension LocationVM: @preconcurrency CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            isDenied = false
            // There are no continuous updates on tvOS
            manager.requestLocation()
            
        case .denied, .restricted:
            isDenied = true
            latitude = nil
            longitude = nil
            
        default:
            isDenied = false
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let coordinate = locations.last?.coordinate else {
            return
        }
        
        latitude = coordinate.latitude
        longitude = coordinate.longitude
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        logger.error("Failed to get the location: \(error)")
    }
}
