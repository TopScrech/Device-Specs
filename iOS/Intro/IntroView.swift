#if os(iOS)
import ScrechKit

struct IntroView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.displayScale) private var displayScale
    
    /// Moment the button was tapped, the outro follows the clock from there
    let outroStart: Date?
    
    /// Whether an unfolded device closes before zooming in
    let folds: Bool
    let home: IntroScreenshot?
    let cover: IntroScreenshot?
    
    /// Receives the size of the outer display if the device is unfolded
    let onFinish: (CGSize?) -> Void
    
    @State private var vm = IntroVM()
    @State private var startDate = Date.now
    @State private var isStopped = false
    @State private var stage = CGRect.zero
    @State private var windowSize = CGSize.zero
    @State private var hingeAngle: Angle?
    @State private var orientation = UIInterfaceOrientation.unknown
    
    private var isLeaving: Bool {
        outroStart != nil
    }
    
    var body: some View {
        let pose = IntroDevicePose(windowSize: windowSize, scale: displayScale, orientation: orientation, hingeAngle: hingeAngle)
        let callouts = vm.callouts(isFolded: pose.fold == .closed)
        let batteryIndex = callouts.firstIndex { $0.step == .battery }
        let total = IntroTimeline.total(calloutCount: callouts.count, batteryIndex: batteryIndex)
        
        TimelineView(.animation(paused: isStopped && !isLeaving)) { context in
            let time = isStopped ? total : context.date.timeIntervalSince(startDate)
            let isFinished = time >= total
            let outroTime = outroStart.map { max(context.date.timeIntervalSince($0), 0) } ?? 0
            
            VStack(spacing: 16) {
                IntroHeaderView()
                    .opacity(isLeaving ? 0 : IntroTimeline.draw(at: time))
                
                Color.clear
                    .onGeometryChange(for: CGRect.self) {
                        $0.frame(in: .global)
                    } action: {
                        stage = $0
                    }
                    .accessibilityElement()
                    .accessibilityLabel(callouts.map { "\($0.caption) \($0.value)" }.joined(separator: ", "))
                
                IntroFooterView(isFinished: isFinished) {
                    onFinish(pose.coverSize)
                }
                    .opacity(isLeaving ? 0 : 1)
            }
            .animation(.smooth(duration: 0.3), value: isLeaving)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                IntroCanvas(
                    model: vm.model(pose: pose),
                    time: time,
                    outroTime: outroTime,
                    folds: folds && pose.fold == .open,
                    home: home,
                    cover: cover,
                    stage: stage,
                    callouts: callouts,
                    chipName: vm.chipName,
                    batteryLevel: vm.batteryLevel,
                    batteryTint: vm.batteryTint
                )
                .onGeometryChange(for: CGSize.self) {
                    $0.size
                } action: {
                    windowSize = $0
                }
                .ignoresSafeArea()
                .accessibilityHidden(true)
            }
            .sensoryFeedback(.selection, trigger: IntroTimeline.calloutIndex(at: time, count: callouts.count))
            .sensoryFeedback(trigger: IntroTimeline.batteryPulse(batteryIndex, at: time)) { _, pulse in
                let progress = Double(pulse) / Double(IntroTimeline.batteryPulseCount)
                return .impact(weight: .medium, intensity: 0.3 + 0.7 * progress)
            }
        }
        .environment(\.colorScheme, .dark)
        .onHingeAngleChange {
            hingeAngle = $0
        }
        .accessibilityAddTraits(.isModal)
        .task {
            await followOrientation()
        }
        .task {
            // Reduce Motion starts with the view already exploded
            let skipped = reduceMotion ? IntroTimeline.tiltEnd : 0
            startDate = .now.addingTimeInterval(-skipped)
            
            // Stops redrawing once everything is on screen
            try? await Task.sleep(for: .seconds(total - skipped + 0.2))
            isStopped = true
        }
    }
    
    /// Turning the device around keeps the size of the window, so nothing else redraws the intro
    private func followOrientation() async {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first
        
        guard let scene else {
            return
        }
        
        orientation = scene.effectiveGeometry.interfaceOrientation
        
        UIDevice.current.beginGeneratingDeviceOrientationNotifications()
        
        defer {
            UIDevice.current.endGeneratingDeviceOrientationNotifications()
        }
        
        let rotations = NotificationCenter.default
            .notifications(named: UIDevice.orientationDidChangeNotification)
            .map { _ in }
        
        for await _ in rotations {
            // The interface turns shortly after the device
            try? await Task.sleep(for: .seconds(0.3))
            orientation = scene.effectiveGeometry.interfaceOrientation
        }
    }
}

#Preview {
    IntroView(outroStart: nil, folds: false, home: nil, cover: nil) { _ in }
}
#endif
