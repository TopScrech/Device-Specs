import ScrechKit
import CoreLocation
@preconcurrency import CoreMotion

@Observable
final class AltimeterVM: NSObject {
    private nonisolated(unsafe) let altimeter = CMAltimeter()
    private var locationManager = CLLocationManager()
    private var isMonitoring = false
    
    /// Altitude in meters compared to where the updates started
    private var measuredAltitude = 0.0
    
    /// Measured altitude at the last reset
    private var baseAltitude = 0.0
    
    var relativeAltitude: String {
        (measuredAltitude - baseAltitude).formatted(.number.precision(.fractionLength(2))) + " m"
    }
    
    private(set) var absoluteAltitude = "0.0 m"
    private(set) var pressureKilo: String?
    
    override init() {
        super.init()
    }
    
    func onAppear() {
        guard !isMonitoring else {
            return
        }
        
        isMonitoring = true
        setupLocationManager()
        startAltimeterUpdates()
    }
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    /// Makes the current altitude the new zero
    func resetRelativeAltitude() {
        baseAltitude = measuredAltitude
    }
    
    /// Every update carries both the relative altitude and the pressure
    private nonisolated func startAltimeterUpdates() {
        guard CMAltimeter.isRelativeAltitudeAvailable() else {
            return
        }

        altimeter.startRelativeAltitudeUpdates(to: .main) { [weak self] data, _ in
            guard let data else {
                return
            }

            let relativeAltitude = data.relativeAltitude.doubleValue
            let pressureInKilopascals = data.pressure.doubleValue

            Task { @MainActor [weak self] in
                self?.measuredAltitude = relativeAltitude
                self?.pressureKilo = pressureInKilopascals.formatted(.number.precision(.fractionLength(2))) + " kPa"
            }
        }
    }
    
    @MainActor
    deinit {
        altimeter.stopRelativeAltitudeUpdates()
        locationManager.stopUpdatingLocation()
    }
}

extension AltimeterVM: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let latestLocation = locations.last {
            absoluteAltitude = latestLocation.altitude.formatted(.number.precision(.fractionLength(2))) + " m"
        }
    }
}
