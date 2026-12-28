import SwiftUI
import StoreKit

#if canImport(Appearance)
import Appearance
#endif

final class ValueStore: ObservableObject {
    static let shared = ValueStore()

    @AppStorage("debug_mode") var debugMode = false
    @AppStorage("storefront_country_code") var storefrontCountryCode: String?

    static func debugValue<Value>(_ liveValue: @autoclosure () -> Value, override: Value) -> Value {
#if os(iOS)
        shared.debugMode ? override : liveValue()
#else
        liveValue()
#endif
    }

#if os(iOS)
    @AppStorage("show_status_bar") var showStatusBar = true
    @AppStorage("current_icon") var currentIcon: AppIcon = .iPhone
#endif
    
#if os(iOS) || os(tvOS)
    @AppStorage("check_beta_software") var checkBetaSoftware = false
#endif
    
#if os(iOS) || os(visionOS)
    @AppStorage("intro_completed") var introCompleted = false
#endif
    
#if canImport(Appearance)
    @AppStorage("appearance") var appearance: Appearance = .system
#endif
}

// MARK: - AI agent availability
extension ValueStore {
    /// AIGC services in China mainland require a CAC filing, so the agent stays hidden on the Chinese storefront
    /// Hidden until the storefront is resolved; an empty code means there is no App Store account and the agent is allowed
    var isAIAgentRegionAllowed: Bool {
        guard let storefrontCountryCode else {
            return false
        }
        
        return storefrontCountryCode != "CHN"
    }
    
    func observeStorefront() async {
        storefrontCountryCode = await Storefront.current?.countryCode ?? ""
        
        for await storefront in Storefront.updates {
            storefrontCountryCode = storefront.countryCode
        }
    }
}
