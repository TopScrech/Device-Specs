import FoundationModels

@available(iOS 26, *)
struct GetDeviceInfo: Tool {
    let name = "getDeviceInfo"
    let description = "Gets information about this device"
    
    @Generable
    struct Arguments {}
    
    func call(arguments: Arguments) async throws -> DeviceInfo {
        await DeviceInfo(
            name: DeviceVM.deviceIdentifier,
            bluetoothVersion: DeviceVM.bluetoothVersion,
            thermalState: DeviceVM.thermalState,
            is_UWB_available: DeviceVM.isUWBAvailable,
            isMagSafeAvailable: DeviceVM.isMagsafeSupported,
            dockConnector: DeviceVM.dockConnector,
            hasDymanicIsland: DisplayVM.hasDynamicIsland,
            support5G: DeviceVM.supports5G,
            supportWirelessCharging: DeviceVM.hasWirelessCharging,
            waterResistance: DeviceVM.waterResistance,
            waterResistanceDescription: DeviceVM.waterResistanceDescription,
            releaseDate: DeviceVM.releaseDate,
            hardwareIdentifier: DeviceVM.hardwareIdentifier
        )
    }
}
