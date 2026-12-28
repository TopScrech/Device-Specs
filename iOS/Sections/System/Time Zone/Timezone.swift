import SwiftUI

struct Timezone: View {
    private var vm = TimezoneVM()
    
    var body: some View {
        List {
            ClockView()
            
            LabeledContent("Time zone", value: vm.timeZone)
                .focusableRow()
            
            LabeledContent("Abbreviation", value: vm.abbreviation)
                .focusableRow()
            
            LabeledContent("Seconds from GMT", value: vm.secondsFromGMT)
                .focusableRow()
            
            LabeledContent("Time zone data version", value: vm.timeZoneDataVersion)
                .focusableRow()
            
            LabeledContent("Autoupdating current", value: vm.autoupdatingCurrent)
                .focusableRow()
            
            if vm.showsDaylightSavingTime {
                Section("Daylight saving time") {
                    if let date = vm.nextDaylightSavingTimeTransition {
                        LabeledContent("Next transition", value: date.formatted())
                            .focusableRow()
                        
                        LabeledContent("Time remaining") {
                            Text(date, style: .relative)
                        }
                        .focusableRow()
                    }
                    
                    if vm.isDaylightSavingTime {
                        LabeledContent("Time offset", value: vm.daylightSavingTimeOffset)
                            .focusableRow()
                    }
                }
            }
            
            Section {
                NavigationLink {
                    KnownTimeZones(vm.knownTimeZones)
                } label: {
                    LabeledContent("Known time zones", value: vm.knownTimeZones.count.description)
                }
            }
        }
        .navigationTitle("Time Zone")
        .scrollIndicators(.never)
    }
}

#Preview {
    NavigationStack {
        Timezone()
    }
    .darkSchemePreferred()
}
