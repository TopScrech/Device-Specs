import AVFoundation
import ImageIO

/// Kept only in memory, so it's gone together with the page
nonisolated struct CapturedPhoto {
    let image: CGImage
    let megapixels: Int
    let readings: CameraReadings
    
    init?(_ photo: AVCapturePhoto) {
        guard
            let data = photo.fileDataRepresentation(),
            let source = CGImageSourceCreateWithData(data as CFData, nil)
        else {
            return nil
        }
        
        // A decoded 48 MP photo takes almost 200 MB, this size is still sharp when zoomed in
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: 4096
        ]
        
        guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        
        let size = photo.resolvedSettings.photoDimensions
        let exif = photo.metadata[kCGImagePropertyExifDictionary as String] as? [String: Any]
        let iso = exif?[kCGImagePropertyExifISOSpeedRatings as String] as? [NSNumber]
        let exposure = exif?[kCGImagePropertyExifExposureTime as String] as? NSNumber
        
        self.image = image
        
        // Rounded the same way as in camera specs
        megapixels = (Int(size.width) * Int(size.height) + 100_000) / 1_000_000
        
        readings = CameraReadings(
            iso: iso?.first?.doubleValue,
            exposure: exposure?.doubleValue
        )
    }
}
