import ScrechKit

/// Capacity of a kind of memory and how much of it is in use
struct MemoryUsageCard: View {
    private let title: LocalizedStringKey
    private let detail: String?
    private let total: String
    private let used: String
    private let free: String
    private let opportunistic: String?
    private let usage: Double?
    private let tint: Gradient
    private let color: Color
    
    init(
        _ title: LocalizedStringKey,
        detail: String? = nil,
        total: String,
        used: String,
        free: String,
        opportunistic: String? = nil,
        usage: Double?,
        tint: Gradient,
        color: Color
    ) {
        self.title = title
        self.detail = detail
        self.total = total
        self.used = used
        self.free = free
        self.opportunistic = opportunistic
        self.usage = usage
        self.tint = tint
        self.color = color
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    HomeCardHeader(title)
                    
                    Spacer()
                    
                    if let detail {
                        Text(detail)
                            .footnote()
                            .secondary()
                    }
                }
                
                HomeValueText(total)
            }
            .accessibilityElement(children: .combine)
            
            MemoryUsageBar(usage ?? 0, tint: tint)
            
            VStack(spacing: 10) {
                MemoryLegendRow("Used", value: used, color: color)
                
                MemoryLegendRow("Free", value: free, color: Color(.systemFill))
                
                if let opportunistic {
                    // Part of the free space, so it has no color of its own
                    MemoryLegendRow("Available for opportunistic usage", value: opportunistic, color: .clear)
                }
            }
        }
        .homeCard()
        .animation(.default, value: used)
        .animation(.default, value: free)
    }
}
