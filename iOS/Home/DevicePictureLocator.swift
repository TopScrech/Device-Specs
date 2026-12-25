#if os(iOS)
import Foundation

// Apple's servers have a picture of each iPhone and iPad in each finish, with the wallpaper on screen
// The addresses are undocumented, so a missing picture must always be handled
nonisolated enum DevicePictureLocator {
    // Apps cannot read the finish of the device, so a neutral one is shown
    // Every model has a picture for at least one of these, which are usually black and silver
    private static let finishes = ["1-1", "1-2"]
    
    /// Addresses to try in order, empty for devices other than iPhone and iPad
    static func urls(for hardwareIdentifier: String) -> [URL] {
        guard let family = ["iPhone", "iPad"].first(where: hardwareIdentifier.hasPrefix) else {
            return []
        }
        
        return finishes.compactMap {
            URL(string: "https://statici.icloud.com/fmipmobile/deviceImages-9.0/\(family)/\(hardwareIdentifier)-\($0)-0/online-infobox__3x.png")
        }
    }
}
#endif
