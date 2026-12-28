import SwiftUI

/// Raw value that can be selected and copied
struct BluetoothValueText: View {
    private let value: String
    
    init(_ value: String) {
        self.value = value
    }
    
    var body: some View {
        Text(verbatim: value)
            .monospaced()
#if !os(tvOS) && !os(watchOS)
            .textSelection(.enabled)
#endif
    }
}
