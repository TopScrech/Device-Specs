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
    
    /// Length of the last recording
    private var duration: Double?
    
    @ObservationIgnored private let recorder = MicRecorder()
    @ObservationIgnored private var task: Task<Void, Never>?
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "DeviceSpecs", category: "MicVM")
    
    var canPlay: Bool {
        duration != nil && state != .recording
    }
    
    /// Time to show, which is the length of the recording when nothing is happening
    var displayedTime: Double {
        state == .idle ? duration ?? 0 : elapsed
    }
    
    var recordingProgress: Double {
        state == .recording ? min(elapsed / Self.maxDuration, 1) : 0
    }
    
    var playbackProgress: Double {
        guard state == .playing, let duration else {
            return 0
        }
        
        return min(elapsed / duration, 1)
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
        
        do {
            try await recorder.startRecording()
            
            duration = nil
            elapsed = 0
            state = .recording
            
            // Also ends when the system interrupts the recording, for example with a call
            while !Task.isCancelled, let sample = await recorder.recordingSample, sample.time < Self.maxDuration {
                show(sample)
                try? await Task.sleep(for: .milliseconds(33))
            }
            
            // Updates the page first, as stopping can take a while
            level = 0
            duration = try await recorder.finishRecording()
        } catch {
            fail(error)
        }
        
        await finish()
    }
    
    private func play() async {
        do {
            try await recorder.startPlayback()
            
            elapsed = 0
            state = .playing
            
            while !Task.isCancelled, let sample = await recorder.playbackSample {
                show(sample)
                try? await Task.sleep(for: .milliseconds(33))
            }
        } catch {
            fail(error)
        }
        
        await finish()
    }
    
    private func show(_ sample: MicSample) {
        level = Self.level(decibels: sample.decibels)
        elapsed = sample.time
    }
    
    private func finish() async {
        state = .idle
        level = 0
        await recorder.finish()
    }
    
    private func fail(_ error: Error) {
        logger.error("Microphone test failed: \(error)")
        isFailed = true
    }
    
    /// Quiet rooms are around -50 dB, 0 dB is the loudest possible sound
    private static func level(decibels: Float) -> Double {
        let silence = -50.0
        let normalized = (Double(decibels) - silence) / -silence
        
        return pow(min(max(normalized, 0), 1), 1.3)
    }
}
