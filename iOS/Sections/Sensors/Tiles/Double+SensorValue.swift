import Foundation

extension Double {
    /// Fixed number of decimals, so that the text does not jump between updates
    func sensorValue(_ decimals: Int, unit: String) -> String {
        formatted(.number.precision(.fractionLength(decimals))) + unit
    }
}
