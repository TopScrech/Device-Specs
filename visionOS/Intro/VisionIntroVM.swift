import SwiftUI

@Observable
final class VisionIntroVM {
    private let battery = BatteryVM()
    private let memory = MemoryVM()
    
    let model = VisionIntroModel.current
    private(set) var callouts: [VisionIntroCallout] = []
    
    @ObservationIgnored private(set) var time = 0.0
    @ObservationIgnored private var onFinish: (() -> Void)?
    
    /// Scales the drawing with the window
    @ObservationIgnored var fit = 1.0
    
    private(set) var outroTime = 0.0
    private(set) var hasStarted = false
    private(set) var isReady = false
    private(set) var isLeaving = false
    
    var pose: VisionIntroPose {
        VisionIntroTimeline.pose(at: time, outroTime: outroTime)
    }
    
    var deviceName: String {
        // The package has no Vision Pro entries, the system knows the product name
        UIDevice.current.model
    }
    
    /// Simulators report a negative level
    private var knownBatteryLevel: Int? {
#if DEBUG
        // Launch argument to check the battery in the simulator, such as -visionIntroBatteryLevel 80
        let simulated = UserDefaults.standard.integer(forKey: "visionIntroBatteryLevel")
        
        if simulated > 0 {
            return simulated
        }
#endif
        guard let level = battery.batteryLevelNumber, level >= 0 else {
            return nil
        }
        
        return level
    }
    
    var batteryLevel: Double {
        Double(knownBatteryLevel ?? 0) / 100
    }
    
    private var total: Double {
        VisionIntroTimeline.total(
            calloutCount: callouts.count,
            hasBattery: callouts.contains { $0.step == .battery }
        )
    }
    
    init() {
        memory.getDiskInfo()
        callouts = VisionIntroStep.allCases.compactMap(callout)
    }
    
    /// Shows the exploded view right away
    func skipMovement() {
        time = VisionIntroTimeline.firstCallout
    }
    
    func advance(by delta: TimeInterval) {
        // A slow first frame would otherwise swallow the start of the animation
        let delta = min(delta, 1 / 20)
        
        if !hasStarted {
            hasStarted = true
        }
        
        if isLeaving {
            outroTime = min(outroTime + delta, VisionIntroTimeline.outroDuration)
            
            if outroTime >= VisionIntroTimeline.outroDuration, let onFinish {
                self.onFinish = nil
                onFinish()
            }
            
            return
        }
        
        time += delta
        
        if !isReady, time >= total {
            isReady = true
        }
    }
    
    func leave(onFinish: @escaping () -> Void) {
        guard !isLeaving else {
            return
        }
        
        self.onFinish = onFinish
        isLeaving = true
    }
    
    private func callout(for step: VisionIntroStep) -> VisionIntroCallout? {
        let value: String? = switch step {
        case .camera: model?.camera
        case .processor: model.map { "\($0.chip) + \($0.coprocessor)" }
        case .memory: memorySize
        case .storage: storageSize
        case .display: model.map { "\($0.displayMegapixels) MP · \($0.refreshRate) Hz" }
        case .battery: knownBatteryLevel.map { (Double($0) / 100).formatted(.percent) }
        }
        
        return value.map {
            VisionIntroCallout(step: step, value: $0, caption: step.category.uppercased())
        }
    }
    
    /// Memory comes in binary gigabytes, 16 GB would read as 17.2 GB in the decimal units used by `MemoryVM`
    private var memorySize: String {
        let bytes = Double(ProcessInfo.processInfo.physicalMemory)
        return "\(Int((bytes / 1_073_741_824).rounded())) GB"
    }
    
    private var storageSize: String? {
        memory.totalDisk.contains { $0.isNumber } ? memory.totalDisk : nil
    }
}
