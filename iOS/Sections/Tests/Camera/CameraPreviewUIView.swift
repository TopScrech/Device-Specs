import AVFoundation
import UIKit

/// SwiftUI has no view for a live camera feed
final class CameraPreviewUIView: UIView {
    var onEvent: ((CameraPreviewEvent) -> Void)?
    
    private var rotationCoordinator: AVCaptureDevice.RotationCoordinator?
    private var rotationObservation: NSKeyValueObservation?
    
    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }
    
    private var previewLayer: AVCaptureVideoPreviewLayer? {
        layer as? AVCaptureVideoPreviewLayer
    }
    
    init(session: AVCaptureSession) {
        super.init(frame: .zero)
        
        previewLayer?.session = session
        
        // Shows everything the sensor sees, including the edges
        previewLayer?.videoGravity = .resizeAspect
        
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
        addGestureRecognizer(UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress)))
        addGestureRecognizer(UIPinchGestureRecognizer(target: self, action: #selector(handlePinch)))
        
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan))
        pan.maximumNumberOfTouches = 1
        addGestureRecognizer(pan)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// Should be called after the session has switched to the device, as every switch creates a new connection
    func followRotation(of device: AVCaptureDevice?) {
        guard let device, device != rotationCoordinator?.device else {
            return
        }
        
        let coordinator = AVCaptureDevice.RotationCoordinator(device: device, previewLayer: previewLayer)
        rotationCoordinator = coordinator
        
        rotationObservation = coordinator.observe(\.videoRotationAngleForHorizonLevelPreview) { [weak self] _, _ in
            Task { @MainActor in
                self?.applyRotation()
            }
        }
        
        applyRotation()
    }
    
    private func applyRotation() {
        guard
            let angle = rotationCoordinator?.videoRotationAngleForHorizonLevelPreview,
            let connection = previewLayer?.connection,
            connection.isVideoRotationAngleSupported(angle)
        else {
            return
        }
        
        connection.videoRotationAngle = angle
        
        // Sensors are in landscape, delayed as this can run during a view update
        Task {
            onEvent?(.rotated(isPortrait: angle.truncatingRemainder(dividingBy: 180) == 90))
        }
    }
    
    @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
        focus(at: recognizer.location(in: self), isLocked: false)
    }
    
    @objc private func handleLongPress(_ recognizer: UILongPressGestureRecognizer) {
        if recognizer.state == .began {
            focus(at: recognizer.location(in: self), isLocked: true)
        }
    }
    
    @objc private func handlePinch(_ recognizer: UIPinchGestureRecognizer) {
        switch recognizer.state {
        case .began: onEvent?(.pinchBegan)
        case .changed: onEvent?(.pinchChanged(scale: recognizer.scale))
        default: break
        }
    }
    
    @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
        switch recognizer.state {
        case .began: onEvent?(.panBegan)
        case .changed: onEvent?(.panChanged(offset: recognizer.translation(in: self).y))
        default: break
        }
    }
    
    private func focus(at location: CGPoint, isLocked: Bool) {
        guard
            let point = previewLayer?.captureDevicePointConverted(fromLayerPoint: location),
            (0...1).contains(point.x),
            (0...1).contains(point.y)
        else {
            return
        }
        
        onEvent?(.focus(location: location, point: point, isLocked: isLocked))
    }
}
