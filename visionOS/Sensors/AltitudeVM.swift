import ScrechKit
import CoreLocation

@Observable
class AltitudeVM: NSObject {
    private var locationManager = CLLocationManager()
    
    private(set) var absoluteAltitude = "0.0 m"
    
    /// Asks for the location permission, so it must wait until the screen is open
    func start() {
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    @MainActor
    deinit {
        locationManager.stopUpdatingLocation()
    }
}

extension AltitudeVM: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let latestLocation = locations.last {
            DispatchQueue.main.async {
                self.absoluteAltitude = String(format: "%.2f m", latestLocation.altitude)
            }
        }
    }
}
