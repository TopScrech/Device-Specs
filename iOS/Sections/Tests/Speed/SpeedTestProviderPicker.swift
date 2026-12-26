import ScrechKit

/// Shows the selected server on a button that is as wide as the start button
struct SpeedTestProviderPicker: View {
    @Binding var provider: SpeedTestProvider
    
    var body: some View {
        Menu {
            Picker("Server", selection: $provider) {
                ForEach(SpeedTestProvider.allCases, id: \.self) {
                    Text(verbatim: $0.title)
                }
            }
            .pickerStyle(.inline)
        } label: {
            HStack {
                Text(verbatim: provider.title)
                    .bold()
                
                Image(systemName: "chevron.up.chevron.down")
                    .imageScale(.small)
                    .secondary()
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity)
        }
        .menuStyle(.button)
        .tint(.primary)
        .accessibilityLabel("Server")
        .accessibilityValue(Text(verbatim: provider.title))
    }
}
