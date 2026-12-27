import Foundation

/// Tone that rises from a low to a high pitch, which makes rattling and missing frequencies easy to hear
nonisolated enum SpeakerSweep {
    static let duration = 8.0
    
    private static let lowestFrequency = 100.0
    private static let highestFrequency = 10_000.0
    private static let sampleRate = 48_000
    private static let amplitude = 0.5
    
    /// Prevents clicks when the tone starts over
    private static let fadeDuration = 0.05
    
    /// Pitch in hertz, rising by the same number of octaves every second
    static func frequency(at time: Double) -> Double {
        lowestFrequency * pow(highestFrequency / lowestFrequency, time / duration)
    }
    
    /// Mono 16-bit WAV file
    static func makeFile() -> Data {
        let sampleCount = Int(duration * Double(sampleRate))
        let bytesPerSample = 2
        let dataSize = sampleCount * bytesPerSample
        let growth = log(highestFrequency / lowestFrequency) / duration
        
        var file = Data(capacity: 44 + dataSize)
        
        func append(_ value: some FixedWidthInteger) {
            withUnsafeBytes(of: value.littleEndian) {
                file.append(contentsOf: $0)
            }
        }
        
        file.append(contentsOf: "RIFF".utf8)
        append(UInt32(36 + dataSize))
        file.append(contentsOf: "WAVEfmt ".utf8)
        append(UInt32(16))
        append(UInt16(1)) // PCM
        append(UInt16(1)) // Channels
        append(UInt32(sampleRate))
        append(UInt32(sampleRate * bytesPerSample))
        append(UInt16(bytesPerSample))
        append(UInt16(bytesPerSample * 8))
        file.append(contentsOf: "data".utf8)
        append(UInt32(dataSize))
        
        for index in 0..<sampleCount {
            let time = Double(index) / Double(sampleRate)
            
            // Integral of the frequency over time
            let phase = 2 * .pi * (frequency(at: time) - lowestFrequency) / growth
            let fade = min(time / fadeDuration, (duration - time) / fadeDuration, 1)
            
            append(Int16(sin(phase) * amplitude * fade * Double(Int16.max)))
        }
        
        return file
    }
}
