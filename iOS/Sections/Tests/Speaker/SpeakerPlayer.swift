import AVFoundation

/// Keeps the audio calls away from the main thread, as they wait for the audio server and would freeze the app if it hangs
actor SpeakerPlayer {
    private let queue = DispatchSerialQueue(label: "SpeakerPlayer")
    private var player: AVAudioPlayer?
    
    /// Has its own thread, so that a hang doesn't block other tasks either
    nonisolated var unownedExecutor: UnownedSerialExecutor {
        queue.asUnownedSerialExecutor()
    }
    
    /// Position in the sweep, missing if nothing is playing
    var time: Double? {
        guard let player, player.isPlaying else {
            return nil
        }
        
        return player.currentTime.truncatingRemainder(dividingBy: SpeakerSweep.duration)
    }
    
    /// Name of the headphones or another accessory that plays the sound instead of the device
    var accessoryName: String? {
        AVAudioSession.sharedInstance().currentRoute.outputs.first {
            $0.portType != .builtInSpeaker && $0.portType != .builtInReceiver
        }?.portName
    }
    
    func play(on output: SpeakerOutput) throws {
        let player = try player ?? AVAudioPlayer(data: SpeakerSweep.makeFile())
        player.numberOfLoops = -1
        self.player = player
        
        // The page could have been closed while the sound was being generated
        try Task.checkCancellation()
        
        try setOutput(output)
        try AVAudioSession.sharedInstance().setActive(true)
        
        player.currentTime = 0
        
        guard player.play() else {
            throw CocoaError(.fileReadUnknown)
        }
    }
    
    /// Switches the speaker without starting the sound over
    func setOutput(_ output: SpeakerOutput) throws {
        // Sound goes to the earpiece by default when recording is also possible, no microphone access is needed
        try AVAudioSession.sharedInstance().setCategory(output == .earpiece ? .playAndRecord : .playback)
        
#if os(visionOS)
        // The sound would otherwise come from the window and reach both ears
        try AVAudioSession.sharedInstance().setIntendedSpatialExperience(.bypassed)
#endif
        
        player?.pan = output.pan
    }
    
    func stop() {
        player?.stop()
        
        // Lets the music of other apps continue
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
