import AVFoundation
import OSLog

@Observable
final class SpeakerVM {
    var output = SpeakerOutput.both
    var isFailed = false
    
    private(set) var playback = SpeakerPlayback()
    
    /// Name of the headphones or another accessory that plays the sound instead of the device
    private(set) var accessoryName: String?
    
    @ObservationIgnored private let player = SpeakerPlayer()
    @ObservationIgnored private var task: Task<Void, Never>?
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "SpeakerVM")
    
    func toggle() {
        if playback.isPlaying {
            stop()
            return
        }
        
        // Waits for the previous sound to clean up, as they share the audio session
        let previous = task
        previous?.cancel()
        
        task = Task {
            await previous?.value
            
            guard !Task.isCancelled else {
                return
            }
            
            await play()
        }
    }
    
    func stop() {
        task?.cancel()
    }
    
    func observeRouteChanges() async {
        accessoryName = await player.accessoryName
        
        for await _ in NotificationCenter.default.notifications(named: AVAudioSession.routeChangeNotification) {
            accessoryName = await player.accessoryName
        }
    }
    
    private func play() async {
        do {
            var currentOutput = output
            try await player.play(on: currentOutput)
            
            // Also ends when the system interrupts the sound, for example with a call
            while !Task.isCancelled, let time = await player.time {
                var synced = playback
                synced.sync(with: time)
                
                // Redraws the page only when something has changed
                if synced != playback {
                    playback = synced
                }
                
                if output != currentOutput {
                    currentOutput = output
                    try await player.setOutput(currentOutput)
                }
                
                try? await Task.sleep(for: .milliseconds(100))
            }
        } catch is CancellationError {
            // The page was closed before the sound started
        } catch {
            logger.error("Speaker test failed: \(error)")
            isFailed = true
        }
        
        // Updates the page first, as stopping can take a while
        playback.stop()
        await player.stop()
    }
}
