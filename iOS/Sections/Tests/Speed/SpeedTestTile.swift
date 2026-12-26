import ScrechKit

struct SpeedTestTile<Value: View>: View {
    private let title: LocalizedStringKey
    private let value: Value
    
    init(_ title: LocalizedStringKey, @ViewBuilder value: () -> Value) {
        self.title = title
        self.value = value()
    }
    
    var body: some View {
        SensorTile(title) {
            value
                .title3(.bold)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .monospacedDigit()
        }
    }
}
