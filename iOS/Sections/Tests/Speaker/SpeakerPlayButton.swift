import SwiftUI

struct SpeakerPlayButton: View {
    let playback: SpeakerPlayback
    let action: () -> Void
    
    var body: some View {
        TimelineView(.animation(paused: !playback.isPlaying)) { context in
            MicPlayButton(
                isPlaying: playback.isPlaying,
                progress: playback.progress(at: context.date),
                action: action
            )
        }
    }
}
