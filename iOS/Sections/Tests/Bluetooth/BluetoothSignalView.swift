import ScrechKit

struct BluetoothSignalView: View {
    private let rssi: Int
    
    init(_ rssi: Int) {
        self.rssi = rssi
    }
    
    /// -100 dBm is barely readable, -40 dBm is right next to the device
    private var strength: Double {
        min(max(Double(rssi + 100) / 60, 0), 1)
    }
    
    var body: some View {
        HStack {
            Text(verbatim: "\(rssi) dBm")
                .footnote()
                .secondary()
                .monospacedDigit()
            
            Image(systemName: "cellularbars", variableValue: strength)
                .accessibilityHidden(true)
        }
    }
}

#Preview {
    VStack {
        BluetoothSignalView(-45)
        
        BluetoothSignalView(-70)
        
        BluetoothSignalView(-95)
    }
    .darkSchemePreferred()
}
