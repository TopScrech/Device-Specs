import FoundationModels

@available(iOS 26, *)
struct GetAccessibilityInfo: Tool {
    let name = "getAccessibilityInfo"
    let description = "Gets which accessibility settings are turned on or off on this device"
    
    @Generable
    struct Arguments {}
    
    @MainActor
    func call(arguments: Arguments) async throws -> AccessibilityInfo {
        let params = AccessibilityVM().filteredParams
        
        return AccessibilityInfo(
            enabledSettings: params.filter { $0.isEnabled == true }.map(\.name.key),
            disabledSettings: params.filter { $0.isEnabled == false }.map(\.name.key)
        )
    }
}
