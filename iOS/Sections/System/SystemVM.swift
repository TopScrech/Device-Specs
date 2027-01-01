import SwiftUI

@Observable
final class SystemVM {
    private(set) var systemUptime = "N/a"
    private(set) var systemActiveTime = "N/a"
    
    static let timeZone = TimeZone.current.abbreviation()
    
    var lang: String {
        Locale.current.identifier
    }
    
    var fontCount: String {
        UIFont.familyNames.count.description
    }
    
    static var systemName: String {
#if os(watchOS)
        WKInterfaceDevice.current().systemName
#else
        UIDevice.current.systemName
#endif
    }
    
    static var systemVersion: String {
#if os(watchOS)
        WKInterfaceDevice.current().systemVersion
#else
        UIDevice.current.systemVersion
#endif
    }
    
    static var operatingSystem: String {
        systemName + " " + systemVersion
    }
    
    static var buildNumber: String {
        let regex = "\\((Build )([A-Za-z0-9]+)\\)"
        let build = ProcessInfo.processInfo.operatingSystemVersionString
        
        guard
            let range = build.range(of: regex, options: .regularExpression)
        else {
            return "-"
        }
        
        return String(build[range])
            .replacing("(Build ", with: "")
            .replacing(")", with: "")
    }
    
    /// Time the system has been awake since the last restart
    func fetchSystemActiveTime() {
        // Despite the name, it does not count the time spent asleep
        let activeTime = ProcessInfo.processInfo.systemUptime
        systemActiveTime = timeFormatter(activeTime)
    }
    
    /// Time since the last restart, including sleep
    func fetchSystemUptime() {
        var bootTime = timeval()
        var mib = [CTL_KERN, KERN_BOOTTIME]
        var size = MemoryLayout<timeval>.stride
        
        let result = sysctl(
            &mib, UInt32(mib.count),
            &bootTime, &size, nil, 0
        )
        
        if result != 0 {
            perror("sysctl")
            systemUptime = "Error fetching boot time"
            return
        }
        
        let bootDate = Date(timeIntervalSince1970: TimeInterval(bootTime.tv_sec))
        let uptime = Date().timeIntervalSince(bootDate)
        
        systemUptime = timeFormatter(uptime)
    }
    
    private func timeFormatter(_ seconds: TimeInterval) -> String {
        let formatter = DateComponentsFormatter()
        
        formatter.allowedUnits = [.day, .hour, .minute, .second]
        formatter.unitsStyle = .abbreviated
        formatter.maximumUnitCount = 4
        
        if let formattedString = formatter.string(from: seconds) {
            return formattedString
        } else {
            return "N/a"
        }
    }
}
