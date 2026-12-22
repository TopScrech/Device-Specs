#if os(iOS)
import SwiftUI
import AVFoundation
import Device

@Observable
final class IntroVM {
    private let battery = BatteryVM()
    private let memory = MemoryVM()
    private let cameraMegapixels = IntroVM.mainCameraMegapixels()
    
    /// The iPhone Duo switches between its models as it folds
    private let model: IntroModel
    
    init() {
        model = .device(.current, isPad: UIDevice.current.userInterfaceIdiom == .pad)
        memory.getDiskInfo()
    }
    
    /// Simulators and unsupported devices report a negative level
    private var knownBatteryLevel: Int? {
        guard let level = battery.batteryLevelNumber, level >= 0 else {
            return nil
        }
        
        return level
    }
    
    var batteryLevel: Double {
        Double(knownBatteryLevel ?? 0) / 100
    }
    
    var batteryTint: Color {
        guard let level = knownBatteryLevel else {
            return .white
        }
        
        return switch level {
        case ...20: .red
        case ...50: .yellow
        default: .green
        }
    }
    
    func callouts(isFolded: Bool) -> [IntroCallout] {
        IntroStep.allCases.compactMap {
            callout(for: $0, isFolded: isFolded)
        }
    }
    
    func model(pose: IntroDevicePose) -> IntroModel {
        var model = switch pose.fold {
        case .none: model
        case .closed: IntroModel.duoClosed
        case .open: IntroModel.duoOpen
        }
        
        model.quarterTurns += pose.quarterTurns
        model.bend = pose.bend
        
        return model
    }
    
    /// Short name printed on the chip, such as A18 for A18 Pro
    var chipName: String? {
        let name = ProcessorVM.cpuName
        
        guard name != "Unknown" else {
            return nil
        }
        
        return name.split(separator: " ").first.map(String.init)
    }
    
    private func callout(for step: IntroStep, isFolded: Bool) -> IntroCallout? {
        let value: String
        var detail: String?
        var tint = Color.white
        
        switch step {
        case .display:
            let cover = isFolded ? DisplayVM.displays.first { $0.role == .outer } : nil
            value = cover.map(DisplayVM.diagonalDescription) ?? DisplayVM.diagonalSize
            detail = "\(DisplayVM.refreshRate) Hz"
            
        case .processor:
            value = ProcessorVM.cpuName
            detail = ProcessorVM.techNode.components(separatedBy: " (").first
            
        case .memory:
            value = memory.totalRAM
            
        case .storage:
            value = memory.totalDisk
            
        case .camera:
            value = cameraMegapixels.map { "\($0) MP" } ?? ""
            
        case .battery:
            value = knownBatteryLevel == nil ? "" : battery.batteryLevel
            tint = batteryTint
        }
        
        guard !value.isEmpty, value != "Unknown" else {
            return nil
        }
        
        let text = [value, detail]
            .compactMap { $0 }
            .filter { !$0.isEmpty && $0 != "Unknown" }
            .joined(separator: " · ")
        
        return IntroCallout(step: step, value: text, caption: step.category.uppercased(), tint: tint)
    }
    
    /// Resolution of the main back camera in marketing megapixels
    private static func mainCameraMegapixels() -> Int? {
        let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
        
        let pixels = device?.formats
            .flatMap(\.supportedMaxPhotoDimensions)
            .map { Int($0.width) * Int($0.height) }
            .max()
        
        // Sensors have slightly more pixels than advertised, 48 MP is 48.77 and 12 MP is 12.19,
        // while 8 MP is 7.99, so the value is rounded down with a small tolerance
        let megapixels = pixels.map { Int(Double($0) / 1_000_000 + 0.1) }
        
        return ValueStore.debugValue(megapixels, override: 48)
    }
}
#endif
