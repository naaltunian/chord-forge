enum RockArrangementGenerator {
    private struct Groove {
        let kickBeats: [Double]
        let bassBeats: [Double]
        let guitarBeats: [Double]
    }

    private static let grooves = [
        Groove(kickBeats: [0, 2], bassBeats: [0, 1, 2, 3], guitarBeats: [0, 1, 2, 3]),
        Groove(kickBeats: [0, 1.5, 2], bassBeats: [0, 1.5, 2, 3.5], guitarBeats: [0, 1.5, 2.5, 3.5]),
    ]

    static func generate(key: MusicalKey, tempoBPM: Int, parts: Set<InstrumentPart>, seed: UInt64) -> Arrangement {
        precondition(tempoBPM > 0, "An arrangement needs a positive tempo")

        let beatsPerBar = 4
        let barDuration = Double(beatsPerBar)
        let degrees: [MusicalKey.Degree] = key.mode == .minor
            ? [.tonic, .sixth, .third, .seventh]
            : [.tonic, .fifth, .sixth, .fourth]
        let chords = degrees.enumerated().map { bar, degree in
            Arrangement.ChordEvent(
                chord: key.chord(at: degree),
                startBeat: Double(bar) * barDuration,
                durationInBeats: barDuration
            )
        }

        let groove = grooves[Int(seed % UInt64(grooves.count))]
        let tracks = InstrumentPart.allCases.filter { parts.contains($0) }.map { part in
            Arrangement.Track(part: part, notes: chords.flatMap { notes(for: part, in: $0, groove: groove) })
        }

        return Arrangement(
            key: key,
            tempoBPM: tempoBPM,
            beatsPerBar: beatsPerBar,
            durationInBeats: Double(chords.count) * barDuration,
            chords: chords,
            tracks: tracks
        )
    }

    private static func notes(
        for part: InstrumentPart,
        in bar: Arrangement.ChordEvent,
        groove: Groove
    ) -> [Arrangement.NoteEvent] {
        func hits(_ sound: Arrangement.NoteEvent.Sound, at beats: [Double], duration: Double) -> [Arrangement.NoteEvent] {
            beats.map { .init(sound: sound, startBeat: bar.startBeat + $0, durationInBeats: duration) }
        }

        switch part {
        case .drums:
            let kicks = hits(.drum(.kick), at: groove.kickBeats, duration: 0.125)
            let snares = hits(.drum(.snare), at: [1, 3], duration: 0.125)
            let hats = hits(.drum(.closedHiHat), at: [0, 0.5, 1, 1.5, 2, 2.5, 3, 3.5], duration: 0.125)
            return (kicks + snares + hats).sorted { $0.startBeat < $1.startBeat }
        case .bass:
            let bassRoot = UInt8(36 + bar.chord.root.chromaticIndex) // C2–B2
            return hits(.pitched(midiNumber: bassRoot), at: groove.bassBeats, duration: 0.5)
        case .rhythmGuitar:
            let guitarRoot = 48 + bar.chord.root.chromaticIndex // C3–B3
            let intervals = [0, bar.chord.quality.thirdInterval, bar.chord.quality.fifthInterval]
            return groove.guitarBeats.flatMap { beat in
                intervals.map { interval in
                    .init(sound: .pitched(midiNumber: UInt8(guitarRoot + interval)),
                          startBeat: bar.startBeat + beat, durationInBeats: 0.5)
                }
            }
        }
    }
}
