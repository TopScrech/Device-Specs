import SwiftUI

struct SpeedTestValueView: View {
    private let value: Double?
    private let unit: LocalizedStringKey
    
    init(_ value: Double?, unit: LocalizedStringKey) {
        self.value = value
        self.unit = unit
    }
    
    /// Slow connections need the fraction, while it's only noise for the fast ones
    private var fractionLength: Int {
        (value ?? 0) < 10 ? 1 : 0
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
