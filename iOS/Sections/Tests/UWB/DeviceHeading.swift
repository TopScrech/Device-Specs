import simd

enum DeviceHeading {
    /// Clockwise angle around the vertical axis (y up), zero along -z
    ///
    /// An iPhone heads where its back points, and where its top points once it lies flat
    /// Rolling it sideways does not change the heading
    static func angle(back: SIMD3<Double>, top: SIMD3<Double>) -> Double? {
        let heading = back + top * max(-back.y, 0)
        
        // There is no heading while the back points straight up
        guard simd_length(SIMD2(heading.x, heading.z)) > 0.2 else {
            return nil
        }
        
        return atan2(heading.x, -heading.z)
    }
    
    /// Heading of an iPhone in its tracked world, the top points along -x of the camera
    static func angle(cameraTransform: simd_float4x4) -> Double? {
        let columns = cameraTransform.columns
        
        return angle(
            back: -SIMD3<Double>(Double(columns.2.x), Double(columns.2.y), Double(columns.2.z)),
            top: -SIMD3<Double>(Double(columns.0.x), Double(columns.0.y), Double(columns.0.z))
        )
    }
    
    /// Turns world vectors so that the heading points along -z
    static func rotation(for angle: Double) -> simd_quatd {
        simd_quatd(angle: angle, axis: [0, 1, 0])
    }
}
