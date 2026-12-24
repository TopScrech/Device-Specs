import ScrechKit

/// Chip package with the chip family on top and its tier below, such as "A20" and "PRO"
struct HomeChipView: View {
    private let family: String
    private let tier: String?
    
    init(_ name: String) {
        let parts = name.split(separator: " ", maxSplits: 1)
        family = String(parts.first ?? "")
        tier = parts.count > 1 ? String(parts[1]).uppercased() : nil
    }
    
    @ScaledMetric private var size = 84.0
    
    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [Color(white: 0.26), Color(white: 0.12)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay {
                RoundedRectangle(cornerRadius: size * 0.2, style: .continuous)
                    .strokeBorder(.white.opacity(0.18))
            }
            .overlay {
                VStack(spacing: 0) {
                    Text(family)
                        .title(.bold)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.yellow, .orange],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    
                    if let tier {
                        Text(tier)
                            .caption2(.bold)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .padding(size * 0.1)
            }
            .frame(width: size, height: size)
            .padding(size * HomeChipPins.inset)
            .background {
                HomeChipPins()
            }
            .environment(\.colorScheme, .dark)
            .accessibilityHidden(true)
    }
}

#Preview {
    HStack {
        HomeChipView("A20 Pro")
        
        HomeChipView("M5")
        
        HomeChipView("A15 Bionic")
    }
    .padding()
    .darkSchemePreferred()
}
