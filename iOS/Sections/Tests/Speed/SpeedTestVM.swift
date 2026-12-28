import Foundation
import Network

#if !os(tvOS)
import NetworkExtension
#endif

@Observable
final class SpeedTestVM {
    static let duration = 8.0
    
    /// Fast connections stop earlier to save data, but not before the result is reliable
    private static let minDuration = 4.0
    private static let sufficientData: Int64 = 500_000_000
    
    /// Data limits per direction
    private static let limit: Int64 = 1_500_000_000
    private static let expensiveLimit: Int64 = 200_000_000
    
    private(set) var phase = SpeedTestPhase.idle
    
    private(set) var results: SpeedTestResults
    
    /// Speed of the running transfer over time
    private(set) var currentHistory: [SpeedTestSample] = []
    
    /// Cellular data or a personal hotspot
    private(set) var isExpensive = false
    
    private var connectionType: SpeedTestConnectionType?
    private var wifiName: String?
#if !os(tvOS)
    private let cellular = CellularVM()
#endif
    
    /// Tests finished since the screen was opened
    private(set) var finishedTests = 0
    
    var isFailed = false
    private(set) var failure = SpeedTestFailure.connection
    
    @ObservationIgnored private var task: Task<Void, Never>?
    
    let history: SpeedTestHistory
    
    init(_ results: SpeedTestResults, history: SpeedTestHistory) {
        self.results = results
        self.history = history
    }
    
    /// Network of the shown results, or the current one if there aren't any
    var connection: SpeedTestConnection? {
        results.connection ?? currentConnection
    }
    
    private var currentConnection: SpeedTestConnection? {
        connectionType.map {
            let name = switch $0 {
            case .wifi: wifiName
#if os(tvOS)
            case .cellular, .ethernet: String?.none
#else
            case .cellular: (cellular.dataService ?? cellular.services.first)?.technology
            case .ethernet: String?.none
#endif
            }
            
            return SpeedTestConnection(type: $0, name: name)
        }
    }
    
    var isRunning: Bool {
        phase != .idle
    }
    
    func monitorNetwork() async {
        for await path in NWPathMonitor() {
            isExpensive = path.isExpensive
#if !os(tvOS)
            wifiName = await NEHotspotNetwork.fetchCurrent()?.ssid
#endif
            connectionType = SpeedTestConnectionType(path)
        }
    }
    
#if !os(tvOS)
    func monitorCellular() async {
        await cellular.monitor()
    }
#endif
    
    func start(with provider: SpeedTestProvider) {
        guard !isRunning else {
            return
        }
        
        results = SpeedTestResults(provider: provider, connection: currentConnection)
        phase = .latency
        
        task = Task {
            await run(with: provider)
        }
    }
    
    /// Keeps the results that are already measured
    func stop() {
        task?.cancel()
        finish()
    }
    
    private func finish() {
        task = nil
        phase = .idle
        currentHistory = []
    }
    
    /// Leaves the state alone once cancelled, as another test could already be running
    private func run(with provider: SpeedTestProvider) async {
        let endpoint: SpeedTestEndpoint
        
        do {
            endpoint = try await SpeedTestEndpoint(provider)
        } catch {
            if !Task.isCancelled {
                fail(error as? SpeedTestFailure ?? .connection)
            }
            
            return
        }
        
        guard !Task.isCancelled else {
            return
        }
        
        let latency = await SpeedTestLatency.measure(to: endpoint.host)
        
        guard !Task.isCancelled else {
            return
        }
        
        results.latency = LatencyStats(latency)
        phase = .download
        let download = await measure(.download, with: endpoint)
        
        guard !Task.isCancelled else {
            return
        }
        
        guard let download else {
            fail()
            return
        }
        
        results.download = download
        phase = .upload
        let upload = await measure(.upload, with: endpoint)
        
        guard !Task.isCancelled else {
            return
        }
        
        guard let upload else {
            fail()
            return
        }
        
        results.upload = upload
        history.add(results)
        finishedTests += 1
        finish()
    }
    
    private func fail(_ failure: SpeedTestFailure = .connection) {
        self.failure = failure
        isFailed = true
        finish()
    }
    
    private func measure(
        _ direction: SpeedTestDirection,
        with endpoint: SpeedTestEndpoint
    ) async -> SpeedTestMeasurement? {
        let transfer = endpoint.transfer(direction)
        let clock = ContinuousClock()
        let start = clock.now
        
        var meter = SpeedMeter()
        var elapsed = 0.0
        let previousDataUsed = results.dataUsed
        currentHistory = []
        
        transfer.start()
        
        let latencyTask = Task {
            await SpeedTestLatency.monitor(to: endpoint.host)
        }
        
        defer {
            latencyTask.cancel()
            transfer.stop()
        }
        
        while elapsed < Self.duration {
            do {
                try await Task.sleep(for: .milliseconds(100))
            } catch {
                return nil
            }
            
            let bytes = transfer.bytes
            elapsed = (clock.now - start) / .seconds(1)
            meter.add(bytes: bytes, at: elapsed)
            currentHistory.append(SpeedTestSample(time: elapsed, speed: meter.current))
            results.dataUsed = previousDataUsed + bytes
            results.server = transfer.location ?? results.server
            
            if transfer.hasFailed {
                // The server can start rejecting requests after enough data is measured
                guard elapsed >= Self.minDuration || bytes >= Self.sufficientData else {
                    return nil
                }
                
                break
            }
            
            if elapsed >= Self.minDuration, bytes >= Self.sufficientData {
                break
            }
            
            // Checked every time, as the device can switch to cellular in the middle of the test
            if bytes >= (isExpensive ? Self.expensiveLimit : Self.limit) {
                break
            }
        }
        
        guard meter.average > 0 else {
            return nil
        }
        
        latencyTask.cancel()
        let latency = LatencyStats(await latencyTask.value)
        
        return SpeedTestMeasurement(speed: meter.average, latency: latency?.median, history: currentHistory)
    }
}
