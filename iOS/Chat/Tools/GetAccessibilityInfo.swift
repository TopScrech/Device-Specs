import FoundationModels

@available(iOS 26, *)
struct GetAccessibilityInfo: Tool {
    let name = "getAccessibilityInfo"
    let description = "Gets which accessibility settings are turned on or off on this device"
    
    @Generable
    struct Arguments {}
    
    @MainActor
    func call(arguments: Arguments) async throws -> AccessibilityInfo {
        let params = AccessibilityVM().params
        
        return AccessibilityInfo(
            enabledSettings: params.filter(\.isEnabled).map(\.name.key),
            disabledSettings: params.filter { !$0.isEnabled }.map(\.name.key)
        )
    }
}
