import AVFoundation

/// Keeps the audio calls away from the main thread, as they wait for the audio server and would freeze the app if it hangs
actor MicRecorder {
    private let queue = DispatchSerialQueue(label: "MicRecorder")
    private let fileURL = URL.temporaryDirectory.appending(path: "Microphone Test.wav")
    
    private var recorder: AVAudioRecorder?
    
    /// Holds the recording in memory, so it's gone together with the page
    private var player: AVAudioPlayer?
    
    /// Has its own thread, so that a hang doesn't block other tasks either
    nonisolated var unownedExecutor: UnownedSerialExecutor {
        queue.asUnownedSerialExecutor()
    }
    
    /// Missing if nothing is being recorded
    var recordingSample: MicSample? {
        guard let recorder, recorder.isRecording else {
            return nil
        }
        
        recorder.updateMeters()
        return MicSample(time: recorder.currentTime, decibels: recorder.averagePower(forChannel: 0))
    }
    
    /// Missing if nothing is playing
    var playbackSample: MicSample? {
        guard let player, player.isPlaying else {
            return nil
        }
        
        player.updateMeters()
        return MicSample(time: player.currentTime, decibels: player.averagePower(forChannel: 0))
    }
    
    func startRecording() throws {
        // Left behind if the app was terminated while recording
        deleteFile()
        try activateSession(.record)
        
        let recorder = try AVAudioRecorder(url: fileURL, settings: [
            AVFormatIDKey: kAudioFormatLinearPCM,
            AVSampleRateKey: 48_000,
            AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16
        ])
        
        recorder.isMeteringEnabled = true
        
        guard recorder.record() else {
            throw CocoaError(.fileWriteUnknown)
        }
        
        player = nil
        self.recorder = recorder
    }
    
    /// - Returns: Length of the recording, missing if it's empty
    func finishRecording() throws -> Double? {
        recorder?.stop()
        recorder = nil
        
        let recording = try AVAudioPlayer(data: Data(contentsOf: fileURL))
        recording.isMeteringEnabled = true
        
        guard recording.duration > 0 else {
            return nil
        }
        
        player = recording
        return recording.duration
    }
    
    func startPlayback() throws {
        guard let player else {
            throw CocoaError(.fileReadUnknown)
        }
        
        try activateSession(.playback)
        player.currentTime = 0
        
        guard player.play() else {
            throw CocoaError(.fileReadUnknown)
        }
    }
    
    /// Keeps the recording for the next playback
    func finish() {
        recorder?.stop()
        recorder = nil
        player?.stop()
        deleteFile()
        
        // Lets the music of other apps continue
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
    
    private func activateSession(_ category: AVAudioSession.Category) throws {
        let session = AVAudioSession.sharedInstance()
        
        try session.setCategory(category)
        try session.setActive(true)
    }
    
    private func deleteFile() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}
