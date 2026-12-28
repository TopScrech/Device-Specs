import SwiftUI

struct LocaleList: View {
    private var vm = LocaleVM()
    
    var body: some View {
        List {
            Section {
                LabeledContent("System language", value: vm.language)
                    .focusableRow()
                
                PreferredLanguagesView(vm.preferredLangs)
                    .focusableRow()
            }
            
            Section {
                LabeledContent("Currency", value: vm.currency)
                    .focusableRow()
            }
            
            Section {
                LabeledContent("System region", value: vm.region)
                    .focusableRow()
                
                LabeledContent("Containing region", value: vm.containingRegion)
                    .focusableRow()
                
                LabeledContent("Continent", value: vm.continent)
                    .focusableRow()
                
                LabeledContent("ISO region", value: vm.isISORegion.yesOrNo())
                    .focusableRow()
            }
            
            Section {
                LabeledContent("Numbering system", value: vm.numberingSystem)
                    .focusableRow()
                
                AvailableNumberingSystemsView(vm.availableNumberingSystems)
                    .focusableRow()
                
                LabeledContent("Metric system", value: vm.metricSystem)
                    .focusableRow()
                
                LabeledContent("Calendar", value: vm.calendar)
                    .focusableRow()
                
                LabeledContent("Hour cycle", value: vm.hourCycle)
                    .focusableRow()
                
                LabeledContent("First day of week", value: vm.firstDayOfWeek)
                    .focusableRow()
            }
            
            Section {
                LabeledContent("Collation", value: vm.collation)
                    .focusableRow()
                
                LabeledContent("Collator identifier", value: vm.collatorIdentifier)
                    .focusableRow()
            }
            
            Section {
                LabeledContent("Decimal separator", value: vm.decimalSeparator)
                    .focusableRow()
                
                LabeledContent("Grouping separator", value: vm.groupingSeparator)
                    .focusableRow()
                
                LabeledContent("Variant", value: vm.variant)
                    .focusableRow()
                
                LabeledContent("Subdivision", value: vm.subdivision)
                    .focusableRow()
                
                LabeledContent("Quotation begin delimiter", value: vm.quotationBeginDelimiter)
                    .focusableRow()
                
                LabeledContent("Quotation end delimiter", value: vm.quotationEndDelimiter)
                    .focusableRow()
                
                LabeledContent("Alternate quotation begin delimiter", value: vm.alternateQuotationBeginDelimiter)
                    .focusableRow()
                
                LabeledContent("Alternate quotation end delimiter", value: vm.alternateQuotationEndDelimiter)
                    .focusableRow()
            }
        }
        .navigationTitle("Locale")
        .scrollIndicators(.never)
    }
}

#Preview {
    NavigationStack {
        LocaleList()
    }
    .darkSchemePreferred()
}
