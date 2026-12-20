import AVFoundation

enum PlaybackPosition: Equatable {
    case countIn(beat: Int, total: Int)
    case loop(beat: Double)

    static func at(
        sampleTime: AVAudioFramePosition,
        countInFrames: AVAudioFrameCount,
        countInBeats: Int,
        loopFrames: AVAudioFrameCount,
        loopBeats: Double
    ) -> PlaybackPosition {
        let frame = max(0, sampleTime)
        if frame < AVAudioFramePosition(countInFrames) && countInBeats > 0 {
            let framesPerBeat = Double(countInFrames) / Double(countInBeats)
            let beat = Int(Double(frame) / framesPerBeat)
            // Match the renderer's rounded click positions, even at fractional frame tempos.
            let nextBeatFrame = AVAudioFramePosition((Double(beat + 1) * framesPerBeat).rounded())
            let elapsedBeats = frame >= nextBeatFrame ? beat + 1 : beat
            return .countIn(beat: elapsedBeats + 1, total: countInBeats)
        }
        return .loop(beat: SampleLoopRenderer.loopBeat(
            at: frame - AVAudioFramePosition(countInFrames), frameCount: loopFrames, durationInBeats: loopBeats
        ))
    }
}

struct SampleLoopRenderer {
    static let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2)!

    private let sampleDirectory: URL
    private var samples: [String: AVAudioPCMBuffer] = [:]
    private static let bassRoots = [36, 37, 38, 39, 40]
    private static let rhythmRoots = [48, 50, 52, 55, 59, 61, 64, 67]
    private static let punkRhythmRoots = [40, 41, 45, 48, 50, 52, 55, 59, 61]
    private static let leadRoots = [64, 67, 71, 72, 74, 77, 80, 82]
    private static let pianoRoots = [55, 57, 60, 62, 64, 67]

    init(sampleDirectory: URL) {
        self.sampleDirectory = sampleDirectory
    }

    mutating func renderCountIn(bars: Int, beatsPerBar: Int, tempoBPM: Int) throws -> AVAudioPCMBuffer? {
        precondition(bars >= 0 && beatsPerBar > 0 && tempoBPM > 0)
        guard bars > 0 else { return nil }
        let beats = bars * beatsPerBar
        let frameCount = AVAudioFrameCount((Double(beats) * Self.format.sampleRate * 60 / Double(tempoBPM)).rounded())
        let buffer = try Self.emptyBuffer(frameCount: frameCount)
        let framesPerBeat = Double(frameCount) / Double(beats)
        let accentedHat = try load("hat-2")
        let hat = try load("hat-1")
        let kick = try load("kick-1")
        let clickFrames = Int(min(Self.format.sampleRate * 0.1, framesPerBeat * 0.45))

        for beat in 0..<beats {
            let startFrame = Int((Double(beat) * framesPerBeat).rounded())
            let isDownbeat = beat.isMultiple(of: beatsPerBar)
            Self.mix(isDownbeat ? accentedHat : hat, into: buffer, at: startFrame,
                     semitones: 0, gain: isDownbeat ? 0.5 : 0.35, gateFrames: clickFrames)
            if isDownbeat {
                Self.mix(kick, into: buffer, at: startFrame, semitones: 0,
                         gain: 0.3, gateFrames: clickFrames)
            }
        }
        return buffer
    }

    mutating func render(_ arrangement: Arrangement) throws -> AVAudioPCMBuffer {
        let framesPerBeat = Self.format.sampleRate * 60 / Double(arrangement.tempoBPM)
        let frameCount = AVAudioFrameCount((arrangement.durationInBeats * framesPerBeat).rounded())
        let loop = try Self.emptyBuffer(frameCount: frameCount)

        for track in arrangement.tracks {
            var previousBeat = -1.0
            var stringIndex = 0
            var onsetIndex = -1
            var drumTakes: [String: Int] = [:]
            for (noteIndex, note) in track.notes.enumerated() {
                if note.startBeat != previousBeat {
                    onsetIndex += 1
                    stringIndex = 0
                    previousBeat = note.startBeat
                }
                let baseFrame = Int((note.startBeat * framesPerBeat).rounded())
                let gateFrames = Int(note.durationInBeats * framesPerBeat)
                switch (track.part, note.sound) {
                case (.drums, .drum(let drum)):
                    let (name, gain): (String, Float)
                    switch drum {
                    case .kick: (name, gain) = ("kick", 0.38)
                    case .snare: (name, gain) = ("snare", 0.32)
                    case .closedHiHat:
                        (name, gain) = ("hat", note.startBeat.truncatingRemainder(dividingBy: 1) == 0 ? 0.13 : 0.08)
                    }
                    let take = drumTakes[name, default: 0] % 2 + 1
                    drumTakes[name, default: 0] += 1
                    let sample = try load("\(name)-\(take)")
                    Self.mix(sample, into: loop, at: baseFrame, semitones: 0, gain: gain)
                case (.bass, .pitched(let midiNumber)):
                    let pitch = Int(midiNumber)
                    let root = Self.closestRoot(to: pitch, in: Self.bassRoots)
                    let sample = try load("bass-\(root)")
                    Self.mix(sample, into: loop, at: baseFrame, semitones: pitch - root,
                             gain: noteIndex.isMultiple(of: 2) ? 0.31 : 0.27, gateFrames: gateFrames)
                case (.rhythmGuitar, .pitched(let midiNumber)):
                    let pitch = Int(midiNumber)
                    let isPunk = arrangement.genre == .punk
                    let roots = isPunk ? Self.punkRhythmRoots : Self.rhythmRoots
                    let root = Self.closestRoot(to: pitch, in: roots)
                    let take = onsetIndex % 2 + 1
                    let prefix = isPunk ? "punk-guitar" : "guitar"
                    let sample = try load("\(prefix)-\(root)-\(take)")
                    let strumSpacing = isPunk ? 0.004 : 0.009
                    let strumOffset = Int(Double(stringIndex) * strumSpacing * Self.format.sampleRate)
                    let gain: Float = isPunk ? (take == 1 ? 0.17 : 0.14) : (take == 1 ? 0.13 : 0.105)
                    Self.mix(sample, into: loop, at: baseFrame + strumOffset, semitones: pitch - root,
                             gain: gain,
                             gateFrames: max(1, gateFrames - strumOffset))
                    stringIndex += 1
                case (.leadGuitar, .pitched(let midiNumber)):
                    let pitch = Int(midiNumber)
                    let root = Self.closestRoot(to: pitch, in: Self.leadRoots)
                    let take = noteIndex % 2 + 1
                    let sample = try load("lead-\(root)-\(take)")
                    Self.mix(sample, into: loop, at: baseFrame, semitones: pitch - root,
                             gain: take == 1 ? 0.18 : 0.15, gateFrames: gateFrames)
                case (.keys, .pitched(let midiNumber)):
                    let pitch = Int(midiNumber)
                    let root = Self.closestRoot(to: pitch, in: Self.pianoRoots)
                    let layer = onsetIndex.isMultiple(of: 2) ? 3 : 2
                    let sample = try load("keys-\(root)-\(layer)")
                    Self.mix(sample, into: loop, at: baseFrame, semitones: pitch - root,
                             gain: layer == 3 ? 0.090 : 0.068, gateFrames: gateFrames)
                default:
                    throw RenderError.invalidNote
                }
            }
        }
        Self.limitPeak(of: loop)
        return loop
    }

    static func loopBeat(at sampleTime: AVAudioFramePosition, frameCount: AVAudioFrameCount, durationInBeats: Double) -> Double {
        guard sampleTime > 0, frameCount > 0 else { return 0 }
        return Double(sampleTime % AVAudioFramePosition(frameCount)) / Double(frameCount) * durationInBeats
    }

    private static func emptyBuffer(frameCount: AVAudioFrameCount) throws -> AVAudioPCMBuffer {
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channels = buffer.floatChannelData else {
            throw RenderError.bufferAllocation
        }
        buffer.frameLength = frameCount
        for channel in 0..<Int(buffer.format.channelCount) {
            channels[channel].update(repeating: 0, count: Int(frameCount))
        }
        return buffer
    }

    private static func closestRoot(to pitch: Int, in roots: [Int]) -> Int {
        roots.min { abs($0 - pitch) < abs($1 - pitch) }!
    }

    private mutating func load(_ name: String) throws -> AVAudioPCMBuffer {
        if let sample = samples[name] { return sample }

        let url = sampleDirectory.appendingPathComponent(name).appendingPathExtension("wav")
        let file = try AVAudioFile(forReading: url)
        guard let sample = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length)) else {
            throw RenderError.bufferAllocation
        }
        try file.read(into: sample)
        guard sample.frameLength >= 2, sample.floatChannelData != nil else {
            throw RenderError.emptySample
        }
        samples[name] = sample
        return sample
    }

    private static func mix(
        _ source: AVAudioPCMBuffer,
        into destination: AVAudioPCMBuffer,
        at startFrame: Int,
        semitones: Int,
        gain: Float,
        gateFrames: Int? = nil
    ) {
        let sourceChannels = source.floatChannelData!
        let outputChannels = destination.floatChannelData!
        let step = pow(2, Double(semitones) / 12) * source.format.sampleRate / format.sampleRate
        let sourceFrames = Int(Double(source.frameLength - 1) / step)
        let remaining = Int(destination.frameLength) - startFrame
        let frames = min(sourceFrames, gateFrames ?? sourceFrames, remaining)
        guard frames > 0 else { return }

        // Short releases prevent clicks when a note ends or a drum tail hits the loop boundary.
        let release = min(frames, Int(format.sampleRate * (gateFrames == nil ? 0.008 : 0.035)))
        let releaseStart = frames - release

        for channel in 0..<Int(destination.format.channelCount) {
            let input = sourceChannels[min(channel, Int(source.format.channelCount) - 1)]
            let output = outputChannels[channel].advanced(by: startFrame)
            for frame in 0..<frames {
                let position = Double(frame) * step
                let index = Int(position)
                let fraction = Float(position - Double(index))
                let value = input[index] + (input[index + 1] - input[index]) * fraction
                let envelope: Float = frame < releaseStart ? 1 : Float(frames - 1 - frame) / Float(release)
                output[frame] += value * gain * envelope
            }
        }
    }

    private static func limitPeak(of buffer: AVAudioPCMBuffer) {
        let channels = buffer.floatChannelData!
        let channelCount = Int(buffer.format.channelCount)
        let frames = Int(buffer.frameLength)
        var peak: Float = 0
        for channel in 0..<channelCount {
            for frame in 0..<frames {
                peak = max(peak, abs(channels[channel][frame]))
            }
        }
        guard peak > 0.92 else { return }
        let gain: Float = 0.92 / peak
        for channel in 0..<channelCount {
            for frame in 0..<frames {
                channels[channel][frame] *= gain
            }
        }
    }

    private enum RenderError: Error {
        case bufferAllocation, emptySample, invalidNote
    }
}
