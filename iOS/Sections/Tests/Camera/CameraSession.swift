import AVFoundation

/// Runs on its own queue, as starting and reconfiguring a session blocks the thread
actor CameraSession {
    /// Only for the preview layer, which can be attached from the main thread
    nonisolated(unsafe) let captureSession = AVCaptureSession()
    
    private let photoOutput = AVCapturePhotoOutput()
    private var input: AVCaptureDeviceInput?
    
    /// The output doesn't retain its delegate
    private var captureDelegate: PhotoCaptureDelegate?
    
    private let queue = DispatchSerialQueue(label: "dev.topscrech.Device-Specs.CameraSession")
    
    nonisolated var unownedExecutor: UnownedSerialExecutor {
        queue.asUnownedSerialExecutor()
    }
    
    /// Takes an identifier, as devices can't be sent between actors
    func use(deviceID: String) throws {
        if input?.device.uniqueID != deviceID {
            guard let device = AVCaptureDevice(uniqueID: deviceID) else {
                throw CameraSessionError.unsupportedConfiguration
            }
            
            try connect(device)
            
            focus(at: CGPoint(x: 0.5, y: 0.5))
        }
        
        if !captureSession.isRunning {
            captureSession.startRunning()
        }
    }
    
    func stop() {
        captureSession.stopRunning()
    }
    
    /// Skipped if the session has already switched to another camera
    func setZoom(_ factor: Double, deviceID: String) {
        guard
            let device = input?.device,
            device.uniqueID == deviceID,
            (try? device.lockForConfiguration()) != nil
        else {
            return
        }
        
        device.videoZoomFactor = min(
            max(factor, device.minAvailableVideoZoomFactor),
            device.maxAvailableVideoZoomFactor
        )
        
        device.unlockForConfiguration()
    }
    
    func setExposureBias(_ bias: Double) {
        guard let device = input?.device, (try? device.lockForConfiguration()) != nil else {
            return
        }
        
        setExposureBias(bias, of: device)
        device.unlockForConfiguration()
    }
    
    /// Uses coordinates of the unrotated sensor from 0 to 1
    func focus(at point: CGPoint, isLocked: Bool = false) {
        guard let device = input?.device, (try? device.lockForConfiguration()) != nil else {
            return
        }
        
        // One-time modes adjust to the point and then lock themselves
        let focusMode = isLocked ? AVCaptureDevice.FocusMode.autoFocus : .continuousAutoFocus
        let exposureMode = isLocked ? AVCaptureDevice.ExposureMode.autoExpose : .continuousAutoExposure
        
        if device.isFocusPointOfInterestSupported, device.isFocusModeSupported(focusMode) {
            device.focusPointOfInterest = point
            device.focusMode = focusMode
        }
        
        if device.isExposurePointOfInterestSupported, device.isExposureModeSupported(exposureMode) {
            device.exposurePointOfInterest = point
            device.exposureMode = exposureMode
        }
        
        setExposureBias(0, of: device)
        device.unlockForConfiguration()
    }
    
    /// The device should be locked for configuration
    private func setExposureBias(_ bias: Double, of device: AVCaptureDevice) {
        let value = min(max(Float(bias), device.minExposureTargetBias), device.maxExposureTargetBias)
        
        device.setExposureTargetBias(value)
    }
    
    func capture(flashMode: AVCaptureDevice.FlashMode, rotationAngle: CGFloat) async throws -> CapturedPhoto {
        // Capturing without an active connection throws an Objective-C exception
        guard
            captureDelegate == nil,
            captureSession.isRunning,
            let connection = photoOutput.connection(with: .video),
            connection.isEnabled,
            connection.isActive
        else {
            throw CameraSessionError.captureFailed
        }
        
        if connection.isVideoRotationAngleSupported(rotationAngle) {
            connection.videoRotationAngle = rotationAngle
        }
        
        let settings = AVCapturePhotoSettings()
        
        // Larger photos would only be upscaled when zoomed in, the smallest is the default
        if input?.device.videoZoomFactor == 1 {
            settings.maxPhotoDimensions = photoOutput.maxPhotoDimensions
        }
        
        if photoOutput.supportedFlashModes.contains(flashMode) {
            settings.flashMode = flashMode
        }
        
        defer {
            captureDelegate = nil
        }
        
        return try await withCheckedThrowingContinuation {
            let delegate = PhotoCaptureDelegate($0)
            captureDelegate = delegate
            
            photoOutput.capturePhoto(with: settings, delegate: delegate)
        }
    }
    
    private func connect(_ device: AVCaptureDevice) throws {
        let newInput = try AVCaptureDeviceInput(device: device)
        
        try replaceInput(with: newInput)
        
        // The format is final only after the configuration is committed
        let largest = device.activeFormat.supportedMaxPhotoDimensions.max {
            Int($0.width) * Int($0.height) < Int($1.width) * Int($1.height)
        }
        
        if let largest {
            photoOutput.maxPhotoDimensions = largest
        }
    }
    
    private func replaceInput(with newInput: AVCaptureDeviceInput) throws {
        captureSession.beginConfiguration()
        
        defer {
            captureSession.commitConfiguration()
        }
        
        if captureSession.canSetSessionPreset(.photo) {
            captureSession.sessionPreset = .photo
        }
        
        if let input {
            captureSession.removeInput(input)
            self.input = nil
        }
        
        guard captureSession.canAddInput(newInput) else {
            throw CameraSessionError.unsupportedConfiguration
        }
        
        captureSession.addInput(newInput)
        input = newInput
        
        if !captureSession.outputs.contains(photoOutput) {
            guard captureSession.canAddOutput(photoOutput) else {
                throw CameraSessionError.unsupportedConfiguration
            }
            
            captureSession.addOutput(photoOutput)
        }
    }
}
