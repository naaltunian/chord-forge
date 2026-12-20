import AVFoundation

@main
struct PlaybackChecks {
    static func main() throws {
        let sampleDirectory = URL(fileURLWithPath: "ChordForge/Samples", isDirectory: true)
        var renderer = SampleLoopRenderer(sampleDirectory: sampleDirectory)
        let all = Set(InstrumentPart.allCases)
        let eMinor = MusicalKey(tonic: PitchClass(.e), mode: .minor)
        let aMinor = MusicalKey(tonic: PitchClass(.a), mode: .minor)

        func render(_ key: MusicalKey, parts: Set<InstrumentPart>, seed: UInt64 = 0, tempo: Int = 100, genre: MusicGenre = .rock) throws -> AVAudioPCMBuffer {
            try renderer.render(ArrangementGenerator.generate(key: key, tempoBPM: tempo, parts: parts, seed: seed, genre: genre))
        }

        let mix = try render(eMinor, parts: all)
        let transposed = try render(aMinor, parts: all)
        let noBass = try render(eMinor, parts: [.drums, .rhythmGuitar])
        let silent = try render(eMinor, parts: [])
        let bass = try render(eMinor, parts: [.bass])
        let drums = try render(eMinor, parts: [.drums])
        let guitar = try render(eMinor, parts: [.rhythmGuitar])
        let lead = try render(eMinor, parts: [.leadGuitar])
        let keys = try render(eMinor, parts: [.keys])
        let leadAndKeys = try render(eMinor, parts: [.leadGuitar, .keys])
        let extended = try render(eMinor, parts: all, seed: 11)

        checkLoopTiming(mix, tempo: 100)
        for tempo in [40, 137, 220] {
            let loop = try render(eMinor, parts: all, tempo: tempo)
            checkLoopTiming(loop, tempo: tempo)
            checkSignal(loop)
        }

        for buffer in [mix, transposed, noBass, bass, drums, guitar, lead, keys, leadAndKeys, extended] {
            checkSignal(buffer)
        }

        precondition(samples(in: silent).allSatisfy { $0 == 0 })
        let withoutBass = samples(in: noBass)
        for (frame, value) in withoutBass.enumerated() {
            let drumsAndGuitar = drums.floatChannelData![0][frame] + guitar.floatChannelData![0][frame]
            precondition(abs(value - drumsAndGuitar) < 0.000_001, "Omitting bass must leave only drums and guitar")
        }
        precondition(samples(in: mix) != withoutBass)
        precondition(withoutBass != samples(in: drums) && withoutBass != samples(in: guitar))
        let leadSignal = samples(in: lead)
        let keysSignal = samples(in: keys)
        precondition(leadSignal != keysSignal)
        for (frame, value) in samples(in: leadAndKeys).enumerated() {
            precondition(abs(value - leadSignal[frame] - keysSignal[frame]) < 0.000_001,
                         "Lead guitar and keys must mix as independent parts")
        }
        precondition(samples(in: mix) != samples(in: transposed))
        precondition(samples(in: mix) != samples(in: extended))
        let repeated = try render(eMinor, parts: all)
        precondition(samples(in: mix) == samples(in: repeated), "Rendering should be deterministic")

        let punk = try render(eMinor, parts: all, tempo: 160, genre: .punk)
        let rockAtSameTempo = try render(eMinor, parts: all, tempo: 160)
        checkLoopTiming(punk, tempo: 160)
        checkSignal(punk)
        precondition(samples(in: punk) != samples(in: rockAtSameTempo))
        for part in all {
            checkSignal(try render(eMinor, parts: [part], tempo: 160, genre: .punk))
        }
        for (tempo, seed) in [(40, UInt64(1)), (220, UInt64(2))] {
            let loop = try render(aMinor, parts: all, seed: seed, tempo: tempo, genre: .punk)
            checkLoopTiming(loop, tempo: tempo)
            checkSignal(loop)
        }

        if CommandLine.arguments.count == 2 {
            let url = URL(fileURLWithPath: CommandLine.arguments[1])
            var settings = mix.format.settings
            settings[AVLinearPCMBitDepthKey] = 16
            settings[AVLinearPCMIsFloatKey] = false
            settings[AVLinearPCMIsNonInterleaved] = false
            let file = try AVAudioFile(forWriting: url, settings: settings)
            try file.write(from: mix)
            try file.write(from: mix)
        }

        print("Playback checks passed")
    }

    private static func checkLoopTiming(_ buffer: AVAudioPCMBuffer, tempo: Int) {
        let framesPerBar = buffer.format.sampleRate * 240 / Double(tempo)
        let loopFrames = AVAudioFramePosition(buffer.frameLength)
        precondition(loopFrames == AVAudioFramePosition((framesPerBar * 4).rounded()),
                     "The buffer must fit four bars at the selected tempo")

        func beat(_ frame: AVAudioFramePosition) -> Double {
            SampleLoopRenderer.loopBeat(at: frame, frameCount: buffer.frameLength, durationInBeats: 16)
        }

        for bar in 1...3 {
            let barStart = AVAudioFramePosition((Double(bar) * framesPerBar).rounded())
            // Both the note scheduler and clock round from fractional audio frames.
            precondition(Int(beat(barStart - 1) / 4) == bar - 1)
            precondition(Int(beat(barStart + 1) / 4) == bar)
        }
        precondition(beat(-1) == 0)
        precondition(Int(beat(loopFrames - 1) / 4) == 3 && beat(loopFrames) == 0)
    }

    private static func checkSignal(_ buffer: AVAudioPCMBuffer) {
        let signal = samples(in: buffer)
        precondition(signal.allSatisfy { $0.isFinite && abs($0) <= 0.921 })
        precondition(signal.contains { abs($0) > 0.01 }, "Each enabled part must produce audio")
        precondition(signal.last == 0, "The loop must reach silence at the boundary")
    }

    private static func samples(in buffer: AVAudioPCMBuffer) -> [Float] {
        Array(UnsafeBufferPointer(start: buffer.floatChannelData![0], count: Int(buffer.frameLength)))
    }
}
