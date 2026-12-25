#if os(iOS)
import SwiftUI
import ImageIO

@Observable
final class DevicePictureVM {
    private(set) var image: Image?
    private(set) var hasFailed = false
    
    @ObservationIgnored private var loadedIdentifier: String?
    
    /// Shows a picture saved earlier without waiting, so that it is there from the first frame
    func showSaved(_ hardwareIdentifier: String) {
        guard loadedIdentifier != hardwareIdentifier else {
            return
        }
        
        image = nil
        hasFailed = false
        
        for request in Self.requests(for: hardwareIdentifier) {
            if let data = URLCache.shared.cachedResponse(for: request)?.data, show(data, for: hardwareIdentifier) {
                return
            }
        }
    }
    
    /// Downloads the picture, unless it is already shown
    func load(_ hardwareIdentifier: String) async {
        guard loadedIdentifier != hardwareIdentifier else {
            return
        }
        
        for request in Self.requests(for: hardwareIdentifier) {
            let data = try? await URLSession.shared.data(for: request).0
            
            guard !Task.isCancelled else {
                return
            }
            
            if let data, show(data, for: hardwareIdentifier) {
                return
            }
        }
        
        // Tried again the next time the tile appears
        hasFailed = true
    }
    
    private func show(_ data: Data, for hardwareIdentifier: String) -> Bool {
        // A missing picture redirects to a web page, which cannot be decoded
        guard let picture = Self.decode(data) else {
            return false
        }
        
        image = picture
        hasFailed = false
        loadedIdentifier = hardwareIdentifier
        return true
    }
    
    // The pictures do not change, so a saved one is used even when it is old or the device is offline
    private static func requests(for hardwareIdentifier: String) -> [URLRequest] {
        DevicePictureLocator.urls(for: hardwareIdentifier).map {
            URLRequest(url: $0, cachePolicy: .returnCacheDataElseLoad)
        }
    }
    
    private static func decode(_ data: Data) -> Image? {
        guard
            let source = CGImageSourceCreateWithData(data as CFData, nil),
            let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else {
            return nil
        }
        
        return Image(decorative: image, scale: 1)
    }
}
#endif
