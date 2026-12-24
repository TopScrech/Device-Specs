import Foundation

nonisolated struct SoftwareRelease: Equatable, Sendable {
    /// Numeric version, such as "26.1"
    let version: String
    let build: String
    /// Version shown to the user, such as "26.1" or "26.2 beta 3"
    let title: String
    
    init(version: String, build: String, title: String? = nil) {
        self.version = version
        self.build = build
        self.title = title ?? version
    }
    
    var major: Int? {
        version.split(separator: ".").first.flatMap { Int($0) }
    }
    
    /// Beta builds end with a lowercase letter, such as "24D5036l"
    private var isBetaBuild: Bool {
        build.last?.isLowercase == true
    }
    
    func isNewer(than other: SoftwareRelease) -> Bool {
        switch compareVersion(to: other) {
        case .orderedDescending:
            return true
            
        case .orderedAscending:
            return false
            
        case .orderedSame:
            // Final builds of one version differ between devices, so only a beta can be superseded
            guard other.isBetaBuild else {
                return false
            }
            
            return !isBetaBuild || build.compare(other.build, options: .numeric) == .orderedDescending
        }
    }
    
    private func compareVersion(to other: SoftwareRelease) -> ComparisonResult {
        let lhs = version.split(separator: ".").map { Int($0) ?? 0 }
        let rhs = other.version.split(separator: ".").map { Int($0) ?? 0 }
        
        for index in 0..<max(lhs.count, rhs.count) {
            let left = index < lhs.count ? lhs[index] : 0
            let right = index < rhs.count ? rhs[index] : 0
            
            if left != right {
                return left > right ? .orderedDescending : .orderedAscending
            }
        }
        
        return .orderedSame
    }
}
