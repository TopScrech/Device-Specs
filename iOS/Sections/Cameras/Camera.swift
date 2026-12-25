import AVFoundation

struct Camera: Identifiable {
    let id = UUID()
    
    let name: String
    let lensApperture: String
    let position: String
    let exposure: String
    let colorSpace: String
    let iso: String
    let manufacturer: String
    let photoHDR: String
    let formats: [AVCaptureDevice.Format]
    
    /// Largest 10-bit HLG format and its highest frame rate, nil when the camera cannot record HDR video
    var hdrVideo: String? {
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
    
    /// Dual-exposure EDR video, a separate feature from 10-bit HDR
    var supportsExtendedDynamicRangeVideo: Bool {
        formats.contains(where: \.isVideoHDRSupported)
    }
    
    var bestFormat: AVCaptureDevice.Format? {
        // Sort formats by highest frame rate first, then by highest resolution
        
        let sortedFormats = formats.sorted { format1, format2 -> Bool in
            // Retrieve the maximum frame rate for each format
            let maxFrameRate1 = format1.videoSupportedFrameRateRanges.map(\.maxFrameRate).max() ?? 0
            let maxFrameRate2 = format2.videoSupportedFrameRateRanges.map(\.maxFrameRate).max() ?? 0
            
            if maxFrameRate1 != maxFrameRate2 {
                // Higher frame rate comes first
                return maxFrameRate1 > maxFrameRate2
            } else {
                // If frame rates are equal, compare resolutions
                let dimensions1 = CMVideoFormatDescriptionGetDimensions(format1.formatDescription)
                let dimensions2 = CMVideoFormatDescriptionGetDimensions(format2.formatDescription)
                
                // Calculate the total number of pixels for each format
                let pixels1 = dimensions1.width * dimensions1.height
                let pixels2 = dimensions2.width * dimensions2.height
                
                // Higher resolution comes first
                return pixels1 > pixels2
            }
        }
        
        return sortedFormats.first
    }
}
