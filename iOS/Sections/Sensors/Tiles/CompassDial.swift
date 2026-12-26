import ScrechKit

/// Dial whose red marker always points north, around an arrow that stands for the device
struct CompassDial: View {
    @ScaledMetric private var size = 132.0
    
    private let heading: Double?
    
    init(_ heading: Double?) {
        self.heading = heading
    }
    
    private var isFacingNorth: Bool {
        guard let heading else {
            return false
        }
        
        return heading >= 355 || heading <= 5
    }
    
    var body: some View {
        ZStack {
            ZStack {
                ForEach(0..<36, id: \.self) { index in
                    CompassTick(isMajor: index.isMultiple(of: 9))
                        .rotationEffect(.degrees(Double(index) * 10))
                }
                
                Image(systemName: "triangle.fill")
                    .footnote()
                    .foregroundStyle(.red)
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top)
            }
            .rotationEffect(.degrees(-(heading ?? 0)))
            
            Image(systemName: "location.north.fill")
                .largeTitle()
                .foregroundStyle(isFacingNorth ? .green : .primary)
        }
        .frame(width: size, height: size)
        .opacity(heading == nil ? 0.4 : 1)
        .accessibilityHidden(true)
    }
}

#Preview {
    CompassDial(40)
        .darkSchemePreferred()
}
