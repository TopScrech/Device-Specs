import Foundation

@Observable
final class LocaleVM {
    private let loc = Locale.current
    
    var language: String {
        loc.identifier
    }
    
    var region: String {
        loc.region?.identifier ?? "-"
    }
    
    var containingRegion: String {
        localizedName(loc.region?.containingRegion)
    }
    
    var isISORegion: Bool? {
        guard let isDefined = loc.region?.isISORegion else {
            return nil
        }
        
        return isDefined
    }
    
    var continent: String {
        localizedName(loc.region?.continent)
    }
    
    var hourCycle: String {
        loc.hourCycle.rawValue
    }
    
    var availableNumberingSystems: [Locale.NumberingSystem] {
        loc.availableNumberingSystems
    }
    
    var numberingSystem: String {
        loc.numberingSystem.identifier
    }
    
    var collation: String {
        loc.collation.identifier
    }
    
    var collatorIdentifier: String {
        loc.collatorIdentifier ?? "-"
    }
    
    var firstDayOfWeek: String {
        var calendar = loc.calendar
        calendar.locale = loc
        
        return calendar.standaloneWeekdaySymbols[calendar.firstWeekday - 1].localizedCapitalized
    }
    
    var decimalSeparator: String {
        loc.decimalSeparator ?? "-"
    }
    
    var groupingSeparator: String {
        loc.groupingSeparator ?? "-"
    }
    
    var variant: String {
        loc.variant?.identifier ?? "-"
    }
    
    var subdivision: String {
        loc.subdivision?.identifier ?? "-"
    }
    
    var quotationBeginDelimiter: String {
        loc.quotationBeginDelimiter ?? "-"
    }
    
    var quotationEndDelimiter: String {
        loc.quotationEndDelimiter ?? "-"
    }
    
    var alternateQuotationBeginDelimiter: String {
        loc.alternateQuotationBeginDelimiter ?? "-"
    }
    
    var alternateQuotationEndDelimiter: String {
        loc.alternateQuotationEndDelimiter ?? "-"
    }
    
    var currency: String {
        guard let code = loc.currency?.identifier else {
            return loc.currencySymbol ?? "-"
        }
        
        guard let symbol = loc.currencySymbol, symbol != code else {
            return code
        }
        
        return "\(code) (\(symbol))"
    }
    
    var metricSystem: String {
        loc.measurementSystem.identifier
    }
    
    var calendar: String {
        loc.calendar.identifier.debugDescription
    }
    
    var preferredLangs: [String] {
        Locale.preferredLanguages
    }
    
    private func localizedName(_ region: Locale.Region?) -> String {
        guard let id = region?.identifier else {
            return "-"
        }
        
        return loc.localizedString(forRegionCode: id) ?? id
    }
}
