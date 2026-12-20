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
    private var countInFrames: AVAudioFrameCount = 0
    private var countInBeats = 0

    init() {
        let resources = Bundle.main.resourceURL ?? Bundle.main.bundleURL
        renderer = SampleLoopRenderer(sampleDirectory: resources.appendingPathComponent("Samples", isDirectory: true))
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: SampleLoopRenderer.format)
    }

    func play(_ arrangement: Arrangement, countInBars: Int) {
        guard !isPlaying else { return }
        playbackError = nil
        var sessionActive = false
        do {
            let buffer = try renderer.render(arrangement)
            let countIn = try renderer.renderCountIn(bars: countInBars, beatsPerBar: arrangement.beatsPerBar,
                                                     tempoBPM: arrangement.tempoBPM)
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            sessionActive = true
            try engine.start()
            if let countIn {
                player.scheduleBuffer(countIn, at: nil)
            }
            player.scheduleBuffer(buffer, at: nil, options: .loops)
            countInFrames = countIn?.frameLength ?? 0
            countInBeats = countInBars * arrangement.beatsPerBar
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

    var position: PlaybackPosition {
        guard isPlaying else { return .loop(beat: 0) }
        var sampleTime: AVAudioFramePosition = 0
        if let renderTime = player.lastRenderTime,
           let playerTime = player.playerTime(forNodeTime: renderTime) {
            // The scheduling clock can lead the speaker output by one downstream presentation delay.
            let latencyFrames = AVAudioFramePosition((player.outputPresentationLatency * playerTime.sampleRate).rounded())
            sampleTime = playerTime.sampleTime - latencyFrames
        }
        return .at(sampleTime: sampleTime, countInFrames: countInFrames, countInBeats: countInBeats,
                   loopFrames: loopFrameCount, loopBeats: loopDurationInBeats)
    }

    private func deactivateSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
