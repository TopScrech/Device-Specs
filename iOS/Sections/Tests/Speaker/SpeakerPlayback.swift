import Foundation

/// Position in the sweep that can be calculated for any frame, as the player itself reports it too rarely for 120 fps
struct SpeakerPlayback: Equatable {
    /// Moment when the sweep was at its beginning, nothing is playing without it
    private var startDate: Date?
    
    /// Keeps the last position after stopping, so the peak fades out where it was
    private var stoppedAt = 0.0
    
    var isPlaying: Bool {
        startDate != nil
    }
    
    func elapsed(at date: Date) -> Double {
        guard let startDate else {
            return stoppedAt
        }
        
        return max(date.timeIntervalSince(startDate), 0)
            .truncatingRemainder(dividingBy: SpeakerSweep.duration)
    }
    
    func progress(at date: Date) -> Double {
        elapsed(at: date) / SpeakerSweep.duration
    }
    
    func frequency(at date: Date) -> Measurement<UnitFrequency> {
        Measurement(value: isPlaying ? SpeakerSweep.frequency(at: elapsed(at: date)) : 0, unit: .hertz)
    }
    
    /// Follows the player, but ignores small differences as correcting them would make the animation jump
    mutating func sync(with playerTime: Double, at date: Date = .now) {
        let difference = abs(elapsed(at: date) - playerTime)
        
        // Positions at the end and at the beginning of the sweep are next to each other
        let drift = min(difference, SpeakerSweep.duration - difference)
        
        if !isPlaying || drift > 0.1 {
            startDate = date.addingTimeInterval(-playerTime)
        }
    }
    
    mutating func stop(at date: Date = .now) {
        stoppedAt = elapsed(at: date)
        startDate = nil
    }
}
