import AVFoundation

/// Exposure values chosen by the camera
nonisolated struct CameraReadings: Equatable {
    var iso: Double?
    
    /// In seconds
    var exposure: Double?
    
    var isoLabel: String {
        iso.map { $0.formatted(.number.precision(.fractionLength(0)).grouping(.never)) } ?? "-"
    }
    
    var exposureLabel: String {
        guard let exposure, exposure > 0, exposure.isFinite else {
            return "-"
        }
        
        if exposure < 0.5 {
            return "1/\(Int((1 / exposure).rounded())) s"
        }
        
        return "\(exposure.formatted(.number.precision(.fractionLength(0...1)))) s"
    }
}
