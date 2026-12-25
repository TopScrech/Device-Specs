import Device

extension DeviceVM {
    static let wifiVersion = Device.current.wifiVersion ?? "Unknown"
}
