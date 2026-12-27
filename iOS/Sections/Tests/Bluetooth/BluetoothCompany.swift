/// Common company identifiers assigned by the Bluetooth SIG
enum BluetoothCompany {
    private static let names: [UInt16: String] = [
        0x0002: "Intel",
        0x0006: "Microsoft",
        0x000A: "Qualcomm",
        0x000D: "Texas Instruments",
        0x004C: "Apple",
        0x0057: "Harman",
        0x0059: "Nordic Semiconductor",
        0x006B: "Polar",
        0x0075: "Samsung",
        0x0087: "Garmin",
        0x009E: "Bose",
        0x00C4: "LG",
        0x00E0: "Google",
        0x012D: "Sony",
        0x0157: "Huami",
        0x0171: "Amazon",
        0x01DA: "Logitech",
        0x027D: "Huawei",
        0x02E5: "Espressif",
        0x038F: "Xiaomi",
        0x0499: "Ruuvi",
        0x05A7: "Sonos"
    ]
    
    static func name(of id: UInt16) -> String? {
        names[id]
    }
}
