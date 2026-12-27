import SwiftUI

/// Spec with the color it has in the usage bar
struct MemoryLegendRow: View {
    private let title: LocalizedStringKey
    private let value: String
    private let color: Color
    
    @ScaledMetric private var dotSize = 10.0
    
    init(_ title: LocalizedStringKey, value: String, color: Color) {
        self.title = title
        self.value = value
        self.color = color
    }
    
    var body: some View {
        HStack {
            Circle()
                .fill(color)
                .frame(width: dotSize, height: dotSize)
                .accessibilityHidden(true)
            
            SpecRow(title, value: value)
        }
    }
}
