import ScrechKit

/// Distance between an iPhone and its Apple Watch, the watch can't measure a direction
struct WatchRangingView: View {
    /// Meters, missing while searching
    let distance: Double?
    
    private var icon: String {
#if os(watchOS)
        "iphone.radiowaves.left.and.right"
#else
        "applewatch.radiowaves.left.and.right"
#endif
    }
    
    var body: some View {
        VStack {
            Image(systemName: icon)
                .largeTitle()
                .foregroundStyle(.tint)
                .symbolEffect(.pulse, isActive: distance == nil)
                .accessibilityHidden(true)
            
            if let distance {
                Text(verbatim: distance.formatted(.number.precision(.fractionLength(2))) + " m")
                    .monospacedDigit()
                    .title(.bold)
                    .contentTransition(.numericText(value: distance))
                    .animation(.default, value: distance)
            }
        }
    }
}

#Preview {
    VStack {
        WatchRangingView(distance: 1.24)
        
        WatchRangingView(distance: nil)
    }
    .darkSchemePreferred()
}
