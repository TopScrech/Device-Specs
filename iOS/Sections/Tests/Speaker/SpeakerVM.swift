import AVFoundation
import OSLog

@Observable
final class SpeakerVM {
    var output = SpeakerOutput.both {
        didSet {
            changeOutput()
        }
    }
    
    var isFailed = false
    
    private(set) var playback = SpeakerPlayback()
    
    /// Name of the headphones or another accessory that plays the sound instead of the device
    private(set) var accessoryName: String?
    
    @ObservationIgnored private var player: AVAudioPlayer?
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
            await play()
        }
    }
    
    func stop() {
        task?.cancel()
    }
    
    func observeRouteChanges() async {
        updateAccessory()
        
        for await _ in NotificationCenter.default.notifications(named: AVAudioSession.routeChangeNotification) {
            updateAccessory()
        }
    }
    
    private func play() async {
        do {
            let player = try await loadPlayer()
            
            // The page could have been closed while the sound was being generated
            guard !Task.isCancelled else {
                return
            }
            
            defer {
                finish()
            }
            
            try applyOutput(to: player)
            try AVAudioSession.sharedInstance().setActive(true)
            
            player.currentTime = 0
            
            guard player.play() else {
                throw CocoaError(.fileReadUnknown)
            }
            
            // Also ends when the system interrupts the sound, for example with a call
            while !Task.isCancelled, player.isPlaying {
                var synced = playback
                synced.sync(with: player.currentTime.truncatingRemainder(dividingBy: SpeakerSweep.duration))
                
                // Redraws the page only when something has changed
                if synced != playback {
                    playback = synced
                }
                
                try? await Task.sleep(for: .milliseconds(100))
            }
            
            player.stop()
        } catch {
            fail(error)
        }
    }
    
    private func loadPlayer() async throws -> AVAudioPlayer {
        if let player {
            return player
        }
        
        let file = await Task.detached {
            SpeakerSweep.makeFile()
        }.value
        
        let player = try AVAudioPlayer(data: file)
        player.numberOfLoops = -1
        self.player = player
        
        return player
    }
    
    /// Switches the speaker without starting the sound over
    private func changeOutput() {
        guard playback.isPlaying, let player else {
            return
        }
        
        do {
            try applyOutput(to: player)
        } catch {
            stop()
            fail(error)
        }
    }
    
    private func applyOutput(to player: AVAudioPlayer) throws {
        // Sound goes to the earpiece by default when recording is also possible, no microphone access is needed
        try AVAudioSession.sharedInstance().setCategory(output == .earpiece ? .playAndRecord : .playback)
        
#if os(visionOS)
        // The sound would otherwise come from the window and reach both ears
        try AVAudioSession.sharedInstance().setIntendedSpatialExperience(.bypassed)
#endif
        
        player.pan = output.pan
    }
    
    private func updateAccessory() {
        accessoryName = AVAudioSession.sharedInstance().currentRoute.outputs.first {
            $0.portType != .builtInSpeaker && $0.portType != .builtInReceiver
        }?.portName
    }
    
    private func finish() {
        playback.stop()
        
        // Lets the music of other apps continue
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
    
    private func fail(_ error: Error) {
        logger.error("Speaker test failed: \(error)")
        isFailed = true
    }
}
