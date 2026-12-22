#if os(iOS)
import ScrechKit

struct IntroView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    let outroTime: Double
    let home: IntroHomeSnapshot?
    let onFinish: () -> Void
    
    @State private var vm = IntroVM()
    @State private var startDate = Date.now
    @State private var isStopped = false
    @State private var stage = CGRect.zero
    
    private var isLeaving: Bool {
        outroTime > 0
    }
    
    var body: some View {
        let callouts = vm.callouts
        let batteryIndex = callouts.firstIndex { $0.step == .battery }
        let total = IntroTimeline.total(calloutCount: callouts.count, batteryIndex: batteryIndex)
        
        TimelineView(.animation(paused: isStopped)) { context in
            let time = isStopped ? total : context.date.timeIntervalSince(startDate)
            let isFinished = time >= total
            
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
                
                IntroFooterView(isFinished: isFinished, action: onFinish)
                    .opacity(isLeaving ? 0 : 1)
            }
            .animation(.smooth(duration: 0.3), value: isLeaving)
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                IntroCanvas(
                    time: time,
                    outroTime: outroTime,
                    home: home,
                    stage: stage,
                    callouts: callouts,
                    chipName: vm.chipName,
                    batteryLevel: vm.batteryLevel,
                    batteryTint: vm.batteryTint
                )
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
        .accessibilityAddTraits(.isModal)
        .task {
            // Reduce Motion starts with the view already exploded
            let skipped = reduceMotion ? IntroTimeline.tiltEnd : 0
            startDate = .now.addingTimeInterval(-skipped)
            
            // Stops redrawing once everything is on screen
            try? await Task.sleep(for: .seconds(total - skipped + 0.2))
            isStopped = true
        }
    }
}

#Preview {
    IntroView(outroTime: 0, home: nil) {}
}
#endif
