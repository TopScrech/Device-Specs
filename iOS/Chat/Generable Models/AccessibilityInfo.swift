import FoundationModels

@Generable
@available(iOS 26, *)
struct AccessibilityInfo {
    @Guide(description: "Names of the accessibility settings that are turned on")
    let enabledSettings: [String]
    
    @Guide(description: "Names of the accessibility settings that are turned off")
    let disabledSettings: [String]
}
