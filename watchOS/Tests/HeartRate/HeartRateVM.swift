import HealthKit
import OSLog

/// Runs a workout that is never saved, as the sensor only measures continuously during workouts
@Observable
final class HeartRateVM: NSObject {
    static var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }
    
    /// Beats per minute, missing until the first measurement
    private(set) var heartRate: Double?
    private(set) var isRunning = false
    
    var isDenied = false
    var isFailed = false
    
    @ObservationIgnored private let store = HKHealthStore()
    @ObservationIgnored private var session: HKWorkoutSession?
    @ObservationIgnored private var builder: HKLiveWorkoutBuilder?
    @ObservationIgnored private var task: Task<Void, Never>?
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "HeartRateVM")
    
    func start() {
        guard !isRunning else {
            return
        }
        
        isRunning = true
        heartRate = nil
        
        task = Task {
            await run()
        }
    }
    
    func stop() {
        task?.cancel()
        task = nil
        
        session?.delegate = nil
        builder?.delegate = nil
        session?.end()
        builder?.discardWorkout()
        session = nil
        builder = nil
        
        isRunning = false
    }
    
    private func run() async {
        do {
            let workoutType = HKObjectType.workoutType()
            try await store.requestAuthorization(toShare: [workoutType], read: [HKQuantityType(.heartRate)])
            
            // The page could have been closed while the permission sheet was shown
            guard !Task.isCancelled else {
                return
            }
            
            // Apps aren't told whether reading is allowed, only whether workouts are
            guard store.authorizationStatus(for: workoutType) == .sharingAuthorized else {
                stop()
                isDenied = true
                return
            }
            
            let configuration = HKWorkoutConfiguration()
            configuration.activityType = .other
            configuration.locationType = .indoor
            
            let session = try HKWorkoutSession(healthStore: store, configuration: configuration)
            let builder = session.associatedWorkoutBuilder()
            builder.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: configuration)
            
            session.delegate = self
            builder.delegate = self
            self.session = session
            self.builder = builder
            
            let date = Date.now
            session.startActivity(with: date)
            try await builder.beginCollection(at: date)
        } catch {
            guard !Task.isCancelled else {
                return
            }
            
            fail(error)
        }
    }
    
    private func fail(_ error: any Error) {
        logger.error("Heart rate test failed: \(error)")
        stop()
        isFailed = true
    }
}

extension HeartRateVM: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilder(
        _ workoutBuilder: HKLiveWorkoutBuilder,
        didCollectDataOf collectedTypes: Set<HKSampleType>
    ) {
        let type = HKQuantityType(.heartRate)
        
        guard
            collectedTypes.contains(type),
            let quantity = workoutBuilder.statistics(for: type)?.mostRecentQuantity()
        else {
            return
        }
        
        let heartRate = quantity.doubleValue(for: .count().unitDivided(by: .minute()))
        
        Task { @MainActor [weak self] in
            if let self, isRunning {
                self.heartRate = heartRate
            }
        }
    }
    
    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}
}

extension HeartRateVM: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(
        _ workoutSession: HKWorkoutSession,
        didChangeTo toState: HKWorkoutSessionState,
        from fromState: HKWorkoutSessionState,
        date: Date
    ) {
        guard toState == .ended else {
            return
        }
        
        let id = ObjectIdentifier(workoutSession)
        
        Task { @MainActor [weak self] in
            if let self, session.map(ObjectIdentifier.init) == id {
                stop()
            }
        }
    }
    
    /// For example, when a workout is started in another app
    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: any Error) {
        let id = ObjectIdentifier(workoutSession)
        
        Task { @MainActor [weak self] in
            if let self, session.map(ObjectIdentifier.init) == id {
                fail(error)
            }
        }
    }
}
