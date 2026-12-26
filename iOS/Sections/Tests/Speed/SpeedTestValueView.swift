import SwiftUI

struct SpeedTestValueView: View {
    private let value: Double?
    private let unit: LocalizedStringKey
    private let fractionLength: Int
    
    /// - Parameter fractionLength: By default only small values have a fraction, as it's noise for the large ones
    init(_ value: Double?, unit: LocalizedStringKey, fractionLength: Int? = nil) {
        self.value = value
        self.unit = unit
        self.fractionLength = fractionLength ?? ((value ?? 0) < 10 ? 1 : 0)
    }
    
    var body: some View {
        if let value {
            Text("\(Text(value, format: .number.precision(.fractionLength(fractionLength)))) \(Text(unit))")
                .monospacedDigit()
        } else {
            Text(verbatim: "-")
        }
    }
}

#Preview {
    VStack {
        SpeedTestValueView(4.27, unit: "Mbps")
        
        SpeedTestValueView(427.9, unit: "Mbps")
        
        SpeedTestValueView(nil, unit: "ms")
    }
    .darkSchemePreferred()
}
