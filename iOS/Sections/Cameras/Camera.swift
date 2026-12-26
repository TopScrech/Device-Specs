import Foundation

struct Camera: Identifiable {
    let id = UUID()
    
    let name: String
    let position: CameraPosition
    
    let lensAperture: Float
    let megapixels: Int?
    
    /// 35 mm equivalent in millimeters, nil before iOS 26 and for combined cameras
    let focalLength: Int?
    
    /// Widest horizontal angle among all formats, in degrees
    let fieldOfView: Double
    
    let exposure: String
    let colorSpace: String
    let iso: String
    let manufacturer: String
    let photoHDR: String
    
    /// Largest 10-bit HLG format and its highest frame rate, nil when the camera cannot record HDR video
    let hdrVideo: String?
    
    /// Dual-exposure EDR video, a separate feature from 10-bit HDR
    let supportsExtendedDynamicRangeVideo: Bool
}
