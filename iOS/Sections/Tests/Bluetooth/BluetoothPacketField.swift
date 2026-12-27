import ScrechKit

struct BluetoothPacketField: View {
    private let title: LocalizedStringKey
    private let value: String
    
    init(_ title: LocalizedStringKey, value: String) {
        self.title = title
        self.value = value
    }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .caption()
                .secondary()
            
            BluetoothValueText(value)
                .footnote()
        }
    }
}
