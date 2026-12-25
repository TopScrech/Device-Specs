import Foundation
import Network

@Observable
final class SpeedTestVM {
    private static let duration = 8.0
    
    /// Fast connections stop earlier to save data, but not before the result is reliable
    private static let minDuration = 4.0
    private static let sufficientData: Int64 = 500_000_000
    
    /// Data limits per direction
    private static let limit: Int64 = 1_500_000_000
    private static let expensiveLimit: Int64 = 200_000_000
    
    private(set) var phase = SpeedTestPhase.idle
    
    private(set) var results = SpeedTestResults()
    
    /// Megabits per second
    private(set) var currentSpeed = 0.0
    
    /// Cellular data or a personal hotspot
    private(set) var isExpensive = false
    
    var isFailed = false
    
    @ObservationIgnored private var task: Task<Void, Never>?
    
    var isRunning: Bool {
        phase != .idle
    }
    
    func monitorNetwork() async {
        for await path in NWPathMonitor() {
            isExpensive = path.isExpensive
        }
    }
    
    func start() {
        guard !isRunning else {
            return
        }
        
        results = SpeedTestResults()
        phase = .latency
        
        task = Task {
            await run()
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
        currentSpeed = 0
    }
    
    /// Leaves the state alone once cancelled, as another test could already be running
    private func run() async {
        let latency = await SpeedTestLatency.measure()
        
        guard !Task.isCancelled else {
            return
        }
        
        results.latency = LatencyStats(latency)
        phase = .download
        let download = await measure(.download)
        
        guard !Task.isCancelled else {
            return
        }
        
        guard let download else {
            fail()
            return
        }
        
        results.download = download
        phase = .upload
        let upload = await measure(.upload)
        
        guard !Task.isCancelled else {
            return
        }
        
        guard let upload else {
            fail()
            return
        }
        
        results.upload = upload
        finish()
    }
    
    private func fail() {
        isFailed = true
        finish()
    }
    
    private func measure(_ direction: SpeedTestDirection) async -> SpeedTestMeasurement? {
        let transfer = SpeedTestTransfer(direction)
        let clock = ContinuousClock()
        let start = clock.now
        
        var meter = SpeedMeter()
        var elapsed = 0.0
        let previousDataUsed = results.dataUsed
        currentSpeed = 0
        
        transfer.start()
        
        let latencyTask = Task {
            await SpeedTestLatency.monitor()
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
            currentSpeed = meter.current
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
        
        return SpeedTestMeasurement(speed: meter.average, latency: latency?.median)
    }
}
