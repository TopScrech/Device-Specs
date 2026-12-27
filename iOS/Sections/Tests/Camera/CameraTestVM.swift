import AVFoundation
import OSLog

@Observable
final class CameraTestVM {
    private(set) var phase = CameraTestPhase.loading
    private(set) var lenses: [CameraLens] = []
    private(set) var selectedLens: CameraLens?
    private(set) var readings = CameraReadings()
    private(set) var photo: CapturedPhoto?
    private(set) var isCapturing = false
    
    /// Triggers the shutter animation
    private(set) var captureCount = 0
    
    /// Triggers the flip animation
    private(set) var sideSwitchCount = 0
    
    /// Falls behind the selected lens until the session has switched to it
    private(set) var activeDevice: AVCaptureDevice?
    
    /// Relative to the main camera, as shown on the zoom buttons
    private(set) var zoom = 1.0
    
    /// In stops, from darker to brighter
    private(set) var exposureBias = 0.0
    private(set) var isFocusLocked = false
    
    var flashMode = CameraFlashMode.auto
    var isPhotoPresented = false
    var isCaptureFailed = false
    
    @ObservationIgnored private var rotationCoordinator: AVCaptureDevice.RotationCoordinator?
    
    private let session = CameraSession()
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "CameraTestVM")
    
    var captureSession: AVCaptureSession {
        session.captureSession
    }
    
    /// Lenses on the same side as the selected one
    var visibleLenses: [CameraLens] {
        lenses.filter {
            $0.device.position == selectedLens?.device.position
        }
    }
    
    /// Values of the zoom buttons
    var zoomStops: [Double] {
        let zooms = visibleLenses.flatMap(\.nativeZooms).map {
            ($0 * 10).rounded() / 10
        }
        
        return Set(zooms).sorted()
    }
    
    var selectedZoomStop: Double? {
        zoomStops.last { $0 <= zoom + 0.01 } ?? zoomStops.first
    }
    
    var isSwitchingLens: Bool {
        phase == .loading || activeDevice != selectedLens?.device
    }
    
    var canSwitchSide: Bool {
        visibleLenses.count < lenses.count
    }
    
    var hasFlash: Bool {
        selectedLens?.device.hasFlash == true
    }
    
    var canCapture: Bool {
        phase == .ready && !isCapturing && activeDevice == selectedLens?.device
    }
    
    func start() async {
        let isAllowed = await AVCaptureDevice.requestAccess(for: .video)
        
        // The page could have been closed while the system alert was shown
        guard !Task.isCancelled else {
            return
        }
        
        guard isAllowed else {
            phase = .denied
            return
        }
        
        lenses = CameraLens.available(at: .back) + CameraLens.available(at: .front)
        
        guard let lens = lenses.first(where: \.isMain) ?? lenses.first else {
            phase = .unavailable
            return
        }
        
        await select(lens, zoom: lens.zoom)
    }
    
    func stop() {
        Task {
            await session.stop()
        }
    }
    
    /// Switches to the longest lens that fits the zoom, the rest is digital
    func setZoom(_ newZoom: Double) {
        guard !isCapturing, let first = visibleLenses.first, let last = visibleLenses.last else {
            return
        }
        
        let zoom = min(max(newZoom, first.zoom), last.zoom * 5)
        let lens = visibleLenses.last { $0.zoom <= zoom + 0.01 } ?? first
        
        if lens == selectedLens {
            self.zoom = zoom
            
            Task {
                await session.setZoom(zoom / lens.zoom, deviceID: lens.id)
            }
        } else {
            Task {
                await select(lens, zoom: zoom)
            }
        }
    }
    
    private func select(_ lens: CameraLens, zoom: Double) async {
        selectedLens = lens
        self.zoom = zoom
        exposureBias = 0
        isFocusLocked = false
        
        do {
            try await session.use(deviceID: lens.id)
            
            // Another lens could have been selected in the meantime
            guard selectedLens == lens else {
                return
            }
            
            // Could have been changed by a pinch while the session was switching
            await session.setZoom(self.zoom / lens.zoom, deviceID: lens.id)
            
            guard selectedLens == lens else {
                return
            }
            
            rotationCoordinator = AVCaptureDevice.RotationCoordinator(device: lens.device, previewLayer: nil)
            activeDevice = lens.device
            phase = .ready
        } catch {
            logger.error("Camera could not be started: \(error)")
            
            if selectedLens == lens {
                phase = .failed
            }
        }
    }
    
    func switchSide() async {
        let otherSide = lenses.filter {
            $0.device.position != selectedLens?.device.position
        }
        
        if let lens = otherSide.first(where: \.isMain) ?? otherSide.first {
            sideSwitchCount += 1
            await select(lens, zoom: lens.zoom)
        }
    }
    
    func focus(at point: CGPoint, isLocked: Bool) {
        exposureBias = 0
        isFocusLocked = isLocked
        
        Task {
            await session.focus(at: point, isLocked: isLocked)
        }
    }
    
    func setExposureBias(_ bias: Double) {
        let bias = min(max(bias, -2), 2)
        exposureBias = bias
        
        Task {
            await session.setExposureBias(bias)
        }
    }
    
    func capture() async {
        guard canCapture else {
            return
        }
        
        isCapturing = true
        captureCount += 1
        
        defer {
            isCapturing = false
        }
        
        do {
            photo = try await session.capture(
                flashMode: hasFlash ? flashMode.captureMode : .off,
                rotationAngle: rotationCoordinator?.videoRotationAngleForHorizonLevelCapture ?? 90
            )
        } catch {
            logger.error("Photo could not be taken: \(error)")
            isCaptureFailed = true
        }
    }
    
    func updateReadings() async {
        while !Task.isCancelled {
            if let activeDevice {
                readings = CameraReadings(
                    iso: Double(activeDevice.iso),
                    exposure: activeDevice.exposureDuration.seconds
                )
            }
            
            try? await Task.sleep(for: .milliseconds(250))
        }
    }
    
    func observeErrors() async {
        for await _ in NotificationCenter.default.notifications(named: AVCaptureSession.runtimeErrorNotification) {
            logger.error("Capture session stopped with an error")
            phase = .failed
        }
    }
}
