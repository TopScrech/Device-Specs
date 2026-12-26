import AVFoundation

extension AVCaptureDevice {
    /// Largest photo resolution in whole megapixels
    var maxPhotoMegapixels: Int? {
        let pixels = formats
            .flatMap(\.supportedMaxPhotoDimensions)
            .map { Int($0.width) * Int($0.height) }
            .max()
        
        // Advertised values are rounded down, except for sensors just short of a whole number, such as 17.98 MP
        return pixels.map { ($0 + 100_000) / 1_000_000 }
    }
    
    var widestFieldOfView: Double {
        Double(formats.map(\.videoFieldOfView).max() ?? 0)
    }
    
    var focalLengthIn35mm: Int? {
        guard #available(iOS 26, *), nominalFocalLengthIn35mmFilm > 0 else {
            return nil
        }
        
        return Int(nominalFocalLengthIn35mmFilm.rounded())
    }
    
    var bestHDRVideo: String? {
        let hdrFormats = formats.filter {
            $0.supportedColorSpaces.contains(.HLG_BT2020)
        }
        
        // Prefer 16:9, since larger 4:3 and square formats are not the advertised video resolutions
        let wideFormats = hdrFormats.filter {
            let size = CMVideoFormatDescriptionGetDimensions($0.formatDescription)
            return size.width * 9 == size.height * 16
        }
        
        let modes = (wideFormats.isEmpty ? hdrFormats : wideFormats).map {
            let size = CMVideoFormatDescriptionGetDimensions($0.formatDescription)
            let fps = $0.videoSupportedFrameRateRanges.map(\.maxFrameRate).max() ?? 0
            return (width: Int(size.width), height: Int(size.height), fps: Int(fps.rounded()))
        }
        
        let best = modes.max {
            ($0.width * $0.height, $0.fps) < ($1.width * $1.height, $1.fps)
        }
        
        return best.map { "\($0.width) x \($0.height) (\($0.fps) fps)" }
    }
}
