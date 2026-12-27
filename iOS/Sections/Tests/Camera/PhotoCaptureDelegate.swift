import AVFoundation

/// Callbacks of one capture come one after another, so the state is never accessed concurrently
nonisolated final class PhotoCaptureDelegate: NSObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    private var continuation: CheckedContinuation<CapturedPhoto, any Error>?
    private var photo: CapturedPhoto?
    
    init(_ continuation: CheckedContinuation<CapturedPhoto, any Error>) {
        self.continuation = continuation
    }
    
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: (any Error)?
    ) {
        if error == nil {
            self.photo = CapturedPhoto(photo)
        }
    }
    
    /// Always the last callback, even if the capture failed
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings,
        error: (any Error)?
    ) {
        if let photo {
            continuation?.resume(returning: photo)
        } else {
            continuation?.resume(throwing: error ?? CameraSessionError.captureFailed)
        }
        
        continuation = nil
    }
}
