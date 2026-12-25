import AVFoundation
import OSLog

@Observable
final class MicVM {
    static let maxDuration = 10.0
    
    private(set) var state = MicState.idle
    
    /// Loudness of the current sound from 0 to 1
    private(set) var level = 0.0
    private(set) var elapsed = 0.0
    
    var isPermissionDenied = false
    var isFailed = false
    
    /// Holds the recording in memory, so it's gone together with the page
    private var player: AVAudioPlayer?
    
    @ObservationIgnored private var task: Task<Void, Never>?
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "MicVM")
    private let fileURL = URL.temporaryDirectory.appending(path: "Microphone Test.wav")
    
    init() {
        // Left behind if the app was terminated while recording
        deleteFile()
    }
    
    var canPlay: Bool {
        player != nil && state != .recording
    }
    
    /// Time to show, which is the length of the recording when nothing is happening
    var displayedTime: Double {
        state == .idle ? player?.duration ?? 0 : elapsed
    }
    
    var recordingProgress: Double {
        state == .recording ? min(elapsed / Self.maxDuration, 1) : 0
    }
    
    var playbackProgress: Double {
        guard state == .playing, let player else {
            return 0
        }
        
        return min(elapsed / player.duration, 1)
    }
    
    func toggleRecording() {
        if state == .recording {
            stop()
        } else {
            run {
                await self.record()
            }
        }
    }
    
    func togglePlayback() {
        if state == .playing {
            stop()
        } else {
            run {
                await self.play()
            }
        }
    }
    
    /// Keeps what has been recorded so far
    func stop() {
        task?.cancel()
    }
    
    /// Waits for the previous action to clean up, as they share the audio session
    private func run(_ action: @escaping () async -> Void) {
        let previous = task
        previous?.cancel()
        
        task = Task {
            await previous?.value
            
            guard !Task.isCancelled else {
                return
            }
            
            await action()
        }
    }
    
    private func record() async {
        let isAllowed = await AVAudioApplication.requestRecordPermission()
        
        // The page could have been closed while the system alert was shown
        guard !Task.isCancelled else {
            return
        }
        
        guard isAllowed else {
            isPermissionDenied = true
            return
        }
        
        defer {
            finish()
            deleteFile()
        }
        
        do {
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
            elapsed = 0
            state = .recording
            
            // Also ends when the system interrupts the recording, for example with a call
            while !Task.isCancelled, recorder.isRecording, recorder.currentTime < Self.maxDuration {
                recorder.updateMeters()
                level = Self.level(decibels: recorder.averagePower(forChannel: 0))
                elapsed = recorder.currentTime
                
                try? await Task.sleep(for: .milliseconds(33))
            }
            
            recorder.stop()
            
            let recording = try AVAudioPlayer(data: Data(contentsOf: fileURL))
            recording.isMeteringEnabled = true
            
            if recording.duration > 0 {
                player = recording
            }
        } catch {
            fail(error)
        }
    }
    
    private func play() async {
        guard let player else {
            return
        }
        
        defer {
            finish()
        }
        
        do {
            try activateSession(.playback)
            
            player.currentTime = 0
            
            guard player.play() else {
                throw CocoaError(.fileReadUnknown)
            }
            
            elapsed = 0
            state = .playing
            
            while !Task.isCancelled, player.isPlaying {
                player.updateMeters()
                level = Self.level(decibels: player.averagePower(forChannel: 0))
                elapsed = player.currentTime
                
                try? await Task.sleep(for: .milliseconds(33))
            }
            
            player.stop()
        } catch {
            fail(error)
        }
    }
    
    private func activateSession(_ category: AVAudioSession.Category) throws {
        let session = AVAudioSession.sharedInstance()
        
        try session.setCategory(category)
        try session.setActive(true)
    }
    
    private func finish() {
        state = .idle
        level = 0
        
        // Lets the music of other apps continue
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
    
    private func fail(_ error: Error) {
        logger.error("Microphone test failed: \(error)")
        isFailed = true
    }
    
    private func deleteFile() {
        try? FileManager.default.removeItem(at: fileURL)
    }
    
    /// Quiet rooms are around -50 dB, 0 dB is the loudest possible sound
    private static func level(decibels: Float) -> Double {
        let silence = -50.0
        let normalized = (Double(decibels) - silence) / -silence
        
        return pow(min(max(normalized, 0), 1), 1.3)
    }
}
