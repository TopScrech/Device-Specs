import SwiftUI

/// Wide tile with a swatch for each color that opens it on the whole screen
struct ColorSwatchesCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HomeCardHeader("Static colors")
            
            HStack(spacing: 12) {
                ForEach(ColorTest.all) { item in
                    NavigationLink {
                        ColorView(item.color)
                    } label: {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(item.color)
                            .strokeBorder(.quaternary)
                            .frame(height: 52)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(item.name))
                }
            }
        }
        .homeCard()
    }
}

#Preview {
    NavigationStack {
        ColorSwatchesCard()
            .padding()
    }
    .darkSchemePreferred()
}
