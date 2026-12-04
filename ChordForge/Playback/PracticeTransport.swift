import AVFoundation
import Observation

@MainActor
@Observable
final class PracticeTransport {
    private(set) var isPlaying = false
    private(set) var playbackError: String?

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var renderer: SampleLoopRenderer
    private var loopFrameCount: AVAudioFrameCount = 0
    private var loopDurationInBeats = 0.0

    init() {
        let resources = Bundle.main.resourceURL ?? Bundle.main.bundleURL
        renderer = SampleLoopRenderer(sampleDirectory: resources.appendingPathComponent("Samples", isDirectory: true))
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: SampleLoopRenderer.format)
    }

    func play(_ arrangement: Arrangement) {
        guard !isPlaying else { return }
        playbackError = nil
        var sessionActive = false
        do {
            let buffer = try renderer.render(arrangement)
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            sessionActive = true
            try engine.start()
            player.scheduleBuffer(buffer, at: nil, options: .loops)
            loopFrameCount = buffer.frameLength
            loopDurationInBeats = arrangement.durationInBeats
            player.play()
            isPlaying = true
        } catch {
            player.stop()
            engine.stop()
            if sessionActive { deactivateSession() }
            playbackError = "Couldn’t start audio. Tap Play to try again."
        }
    }

    func stop() {
        guard isPlaying else { return }
        player.stop()
        engine.stop()
        isPlaying = false
        deactivateSession()
    }

    var currentBeat: Double {
        guard isPlaying, let renderTime = player.lastRenderTime,
              let playerTime = player.playerTime(forNodeTime: renderTime) else { return 0 }

        // The scheduling clock can lead the speaker output by one downstream presentation delay.
        let latencyFrames = AVAudioFramePosition((player.outputPresentationLatency * playerTime.sampleRate).rounded())
        return SampleLoopRenderer.loopBeat(at: playerTime.sampleTime - latencyFrames,
                                           frameCount: loopFrameCount, durationInBeats: loopDurationInBeats)
    }

    private func deactivateSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
