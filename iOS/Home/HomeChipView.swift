import ScrechKit

/// Chip tile with the chip family on top and its tier below in the same size, such as "A20" and "Pro"
struct HomeChipView: View {
    private let family: String
    private let tier: String?
    private let style: HomeChipStyle
    private let hasGlow: Bool
    
    init(_ name: String, hasGlow: Bool = true) {
        let parts = name.split(separator: " ", maxSplits: 1)
        let family = String(parts.first ?? "")
        let tier = parts.count > 1 ? String(parts[1]) : nil
        
        self.family = family
        self.tier = tier
        
        let style = HomeChipStyle(family: family, tier: tier)
        self.style = style
        self.hasGlow = hasGlow && style.hasGlow
    }
    
    @ScaledMetric private var scaledSize = 120.0
    
    /// Capped so the tile still fits its card at large text sizes on narrow iPhones
    private var size: Double {
        min(scaledSize, 132)
    }
    
    /// One string, so both lines always shrink together
    private var title: AttributedString {
        var title = AttributedString(family)
        title.foregroundColor = .white
        
        if let tier {
            var secondLine = AttributedString("\n" + tier)
            secondLine.foregroundColor = style.tierColor
            title += secondLine
        }
        
        return title
    }
    
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.24, style: .continuous)
        
        Text(title)
            .font(.system(size: size * (tier == nil ? 0.36 : 0.27), weight: .semibold))
            .multilineTextAlignment(.center)
            .lineLimit(tier == nil ? 1 : 2)
            .minimumScaleFactor(0.4)
            .padding(size * 0.08)
            .frame(width: size, height: size)
            .background(style.fill, in: shape)
            .overlay {
                shape
                    .strokeBorder(style.rim, lineWidth: size * (style.hasGlow ? 0.017 : 0.012))
            }
            .background {
                if hasGlow {
                    shape
                        .stroke(style.rim, lineWidth: size * 0.08)
                        .blur(radius: size * 0.09)
                }
            }
            .accessibilityHidden(true)
    }
}

#Preview {
    let names = ["A19", "A15 Bionic", "A10X Fusion", "A20 Pro", "A17 Pro", "M5", "M4 Max", "Unknown"]
    
    LazyVGrid(columns: [GridItem(), GridItem()], spacing: 32) {
        ForEach(names, id: \.self) {
            HomeChipView($0)
        }
    }
    .padding()
    .darkSchemePreferred()
}
