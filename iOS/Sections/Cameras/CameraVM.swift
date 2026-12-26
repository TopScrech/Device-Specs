import AVFoundation
import Device

@Observable
final class CameraVM {
    private(set) var cameras: [Camera] = []
    
    /// Capture hardware support, regardless of regional availability
    static let hasAppleReferenceImage = Device.current.has(.appleReferenceImage)
    
    static let hasLidar = Device.current.has(.lidar)
    let hasLidarText = hasLidar ? "LiDAR" : ""
    
#if os(iOS)
    /// Largest photo resolution of the back wide camera, in whole megapixels
    static var mainCameraMegapixels: Int? {
        ValueStore.debugValue(liveMainCameraMegapixels, override: 48)
    }
    
    private static let liveMainCameraMegapixels: Int? = {
        AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)?.maxPhotoMegapixels
    }()
#endif
    
    init(cameras: [Camera] = []) {
        self.cameras = cameras
    }
    
    func load() {
        guard cameras.isEmpty else { return }
        
        test()
    }
    
    private func numberToString<T: Numeric>(_ value: T) -> String {
        if let doubleValue = value as? Float {
            String(format: "%g", doubleValue)
            
        } else if let floatValue = value as? Double {
            String(format: "%g", floatValue)
            
        } else {
            String(describing: value)
        }
    }
    
    func parseDevice(_ device: AVCaptureDevice) -> Camera? {
        let position: CameraPosition
        var exposure = ""
        var colorSpace = ""
        var photoHDR: HDRGeneration?
        
        let manufacturer = device.manufacturer
        let iso = numberToString(device.iso)
        let name = device.localizedName
        
        switch device.activeColorSpace {
        case .HLG_BT2020:
            colorSpace = "HLG_BT2020"
            
        case .P3_D65:
            colorSpace = "P3_D65"
            
        case .sRGB:
            colorSpace = "sRGB"
            
        case .appleLog:
            colorSpace = "Apple Log"
            
        default:
            colorSpace = "Unknown"
        }
        
        switch device.exposureMode {
        case .autoExpose:
            exposure = "Auto"
            
        case .continuousAutoExposure:
            exposure = "Continuous Auto"
            
        case .locked:
            exposure = "Locked"
            
        case .custom:
            exposure = "Custom"
            
        default:
            exposure = "Unknown"
        }
        
        switch device.position {
        case .back:
            position = .back
            photoHDR = Device.current.cameraHDR?.rear
            
        case .front:
            position = .front
            photoHDR = Device.current.cameraHDR?.front
            
        default:
            return nil
        }
        
        return Camera(
            name: name,
            position: position,
            lensAperture: device.lensAperture,
            megapixels: device.maxPhotoMegapixels,
            focalLength: device.focalLengthIn35mm,
            fieldOfView: device.widestFieldOfView,
            exposure: exposure,
            colorSpace: colorSpace,
            iso: iso,
            manufacturer: manufacturer,
            photoHDR: photoHDR?.name ?? "-",
            hdrVideo: device.bestHDRVideo,
            supportsExtendedDynamicRangeVideo: device.formats.contains(where: \.isVideoHDRSupported)
        )
    }
    
    func test() {
        // Combined cameras, such as the triple or the TrueDepth one, only repeat the specs of these
        let deviceTypes: [AVCaptureDevice.DeviceType] = [
            .builtInWideAngleCamera,
            .builtInUltraWideCamera,
            .builtInTelephotoCamera
        ]
        
        let discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: deviceTypes,
            mediaType: .video,
            position: .back
        )
        
        let discoverySession2 = AVCaptureDevice.DiscoverySession(
            deviceTypes: deviceTypes,
            mediaType: .video,
            position: .front
        )
        
        let allDevices = discoverySession.devices + discoverySession2.devices
        
        cameras = allDevices.compactMap {
            parseDevice($0)
        }
        
        //        var maxResolution = CMVideoDimensions(width: 0, height: 0)
        //        var maxResolutionFrameRate = 0.0
        //
        //        var maxFrameRate = 0.0
        //        var maxFrameRateResolution = CMVideoDimensions(width: 0, height: 0)
        //
        //        for format in device.formats {
        //            let dimensions = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
        //
        //            // Check for maximum resolution
        //            if dimensions.width * dimensions.height > maxResolution.width * maxResolution.height {
        //                maxResolution = dimensions
        //
        //                // Find the maximum frame rate for this resolution
        //                if let highestFrameRate = format.videoSupportedFrameRateRanges.map(\.maxFrameRate).max() {
        //                    maxResolutionFrameRate = highestFrameRate
        //                }
        //            }
        //
        //            // Iterate through all frame rate ranges to find the highest frame rate
        //            for range in format.videoSupportedFrameRateRanges {
        //                if range.maxFrameRate > maxFrameRate {
        //                    maxFrameRate = range.maxFrameRate
        //                    maxFrameRateResolution = dimensions
        //                }
        //            }
        //        }
        //
        //        // Construct the max video resolution string, e.g., "3840 x 2160 @ 30fps"
        //        if maxResolution.width != 0 && maxResolution.height != 0 {
        //            backMaxVideoResolution = "\(maxResolution.width) x \(maxResolution.height) @ \(Int(maxResolutionFrameRate))fps"
        //        } else {
        //            backMaxVideoResolution = "N/A"
        //        }
        //
        //        // Construct the max frame rate info string, e.g., "60fps @ 1920 x 1080"
        //        if maxFrameRate > 0 && maxFrameRateResolution.width != 0 && maxFrameRateResolution.height != 0 {
        //            backMaxFrameRateInfo = "\(Int(maxFrameRate))fps @ \(maxFrameRateResolution.width) x \(maxFrameRateResolution.height)"
        //        } else {
        //            backMaxFrameRateInfo = "N/A"
        //        }
        //
        //        // Optical Stabilization Support (Cinematic Stabilization as an example)
        //        backOpticalStabilization = device.activeFormat.isVideoStabilizationModeSupported(.cinematic)
        //
        //        // Exposure Duration Range
        //        let minExposureSeconds = CMTimeGetSeconds(device.activeFormat.minExposureDuration)
        //        let maxExposureSeconds = CMTimeGetSeconds(device.activeFormat.maxExposureDuration)
        //        backExposureRange = String(format: "Speed Range: %.5f - %.5f seconds", minExposureSeconds, maxExposureSeconds)
        //
        // Print the collected information
        //        logger.info("Camera Aperture: \(backAperture)")
        //        logger.info("Camera Max Video Resolution: \(backMaxVideoResolution)")
        //        logger.info("Camera Max Frame Rate: \(backMaxFrameRateInfo)")
        //        logger.info("Camera Optical Stabilization: \(backOpticalStabilization)")
        //        logger.info("Camera Exposure Range: \(backExposureRange)")
    }
}
