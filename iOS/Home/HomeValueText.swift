import ScrechKit

/// Shows a value such as "512 GB" with the number large and the unit smaller
struct HomeValueText: View {
    private let value: String
    private let suffix: LocalizedStringKey?
    
    init(_ value: String, suffix: LocalizedStringKey? = nil) {
        self.value = value
        self.suffix = suffix
    }
    
    private var number: String {
        String(value.split(separator: " ", maxSplits: 1).first ?? "")
    }
    
    private var unit: String {
        let parts = value.split(separator: " ", maxSplits: 1)
        return parts.count > 1 ? String(parts[1]) : ""
    }
    
    private var isNumeric: Bool {
        !number.isEmpty && number.allSatisfy { $0.isNumber || $0 == "." || $0 == "," }
    }
    
    var body: some View {
        Group {
            if isNumeric {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(verbatim: number)
                        .title(.bold)
                    
                    Group {
                        if !unit.isEmpty {
                            Text(verbatim: unit)
                        }
                        
                        if let suffix {
                            Text(suffix)
                        }
                    }
                    .title3()
                    .secondary()
                }
            } else {
                Text(value.isEmpty ? "-" : value)
                    .title(.bold)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
#if !os(tvOS)
        // On tvOS the focus animation would also animate the digits
        .contentTransition(.numericText())
#endif
    }
}

#Preview {
    VStack(alignment: .leading) {
        HomeValueText("512 GB", suffix: "free")
        HomeValueText("4", suffix: "cameras")
        HomeValueText("Wi-Fi")
    }
    .darkSchemePreferred()
}
