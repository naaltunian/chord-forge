enum RockArrangementGenerator {
    private struct ProgressionChord {
        let degree: MusicalKey.Degree
        let quality: Chord.Quality?
        let alteration: Int

        init(_ degree: MusicalKey.Degree, _ quality: Chord.Quality? = nil, alteration: Int = 0) {
            self.degree = degree
            self.quality = quality
            self.alteration = alteration
        }
    }

    private static let majorProgressions: [[ProgressionChord]] = [
        [.init(.tonic), .init(.fifth), .init(.sixth), .init(.fourth)],
        [.init(.tonic), .init(.fourth), .init(.tonic), .init(.fifth, .dominantSeventh)],
        [.init(.tonic, .majorSeventh), .init(.second, .minorSeventh), .init(.fifth, .dominantNinth), .init(.tonic, .sixth)],
        [.init(.tonic, .addedNinth), .init(.seventh, .major, alteration: -1), .init(.fourth, .suspendedSecond), .init(.fifth, .suspendedFourth)],
        [.init(.tonic, .power), .init(.fourth, .power), .init(.sixth, .power), .init(.fifth, .power)],
        [.init(.tonic, .majorNinth), .init(.sixth, .minorSeventh), .init(.second, .minorNinth), .init(.fifth, .dominantThirteenth)],
        [.init(.tonic), .init(.third), .init(.sixth), .init(.second, .minorSeventh)],
        [.init(.tonic), .init(.tonic, .augmented), .init(.fourth), .init(.fourth, .minorSixth)],
        [.init(.tonic), .init(.second, .halfDiminishedSeventh), .init(.fifth, .dominantFlatNinth), .init(.tonic, .majorSeventh)],
        [.init(.tonic, .sixth), .init(.fourth, .majorSeventh), .init(.seventh), .init(.tonic)],
        [.init(.tonic, .addedNinth), .init(.sixth, .minorNinth), .init(.fourth, .majorNinth), .init(.fifth, .suspendedDominantSeventh)],
        [.init(.tonic), .init(.fourth), .init(.fifth, .dominantEleventh), .init(.fifth, .dominantSharpNinth)],
    ]

    private static let minorProgressions: [[ProgressionChord]] = [
        [.init(.tonic), .init(.sixth), .init(.third), .init(.seventh)],
        [.init(.tonic), .init(.fourth), .init(.sixth), .init(.fifth, .dominantSeventh)],
        [.init(.tonic, .minorSeventh), .init(.fourth, .minorSeventh), .init(.second, .halfDiminishedSeventh), .init(.fifth, .dominantFlatNinth)],
        [.init(.tonic, .minorAddedNinth), .init(.sixth, .majorSeventh), .init(.third, .majorNinth), .init(.seventh, .suspendedFourth)],
        [.init(.tonic, .power), .init(.sixth, .power), .init(.seventh, .power), .init(.fifth, .power)],
        [.init(.tonic, .minorNinth), .init(.fourth, .minorNinth), .init(.sixth, .majorNinth), .init(.fifth, .dominantThirteenth)],
        [.init(.tonic), .init(.fourth), .init(.tonic, .minorSixth), .init(.fifth, .dominantSeventh)],
        [.init(.tonic), .init(.tonic, .minorMajorSeventh), .init(.tonic, .minorSeventh), .init(.tonic, .minorSixth)],
        [.init(.tonic), .init(.third, .augmented), .init(.sixth), .init(.fifth, .suspendedFourth)],
        [.init(.tonic), .init(.fourth), .init(.seventh, .diminishedSeventh, alteration: 1), .init(.tonic)],
        [.init(.tonic), .init(.seventh, .addedNinth), .init(.sixth, .suspendedSecond), .init(.fifth, .suspendedDominantSeventh)],
        [.init(.tonic, .minorNinth), .init(.fourth, .minorSeventh), .init(.fifth, .dominantEleventh), .init(.fifth, .dominantSharpNinth)],
    ]

    private struct Groove {
        let kickBeats: [Double]
        let bassBeats: [Double]
        let guitarBeats: [Double]
        let leadPhrase: [(beat: Double, tone: Int, duration: Double)]
    }

    private static let grooves = [
        Groove(
            kickBeats: [0, 2], bassBeats: [0, 1, 2, 3], guitarBeats: [0, 1, 2, 3],
            leadPhrase: [(1.5, 2, 0.4), (2, 1, 0.6), (3, 0, 0.75)]
        ),
        Groove(
            kickBeats: [0, 1.5, 2], bassBeats: [0, 1.5, 2, 3.5], guitarBeats: [0, 1.5, 2.5, 3.5],
            leadPhrase: [(1, 0, 0.4), (1.5, 1, 0.4), (2.5, 2, 1)]
        ),
    ]

    static func generate(key: MusicalKey, tempoBPM: Int, parts: Set<InstrumentPart>, seed: UInt64) -> Arrangement {
        precondition(tempoBPM > 0, "An arrangement needs a positive tempo")

        let beatsPerBar = 4
        let barDuration = Double(beatsPerBar)
        let patterns = key.mode == .minor ? minorProgressions : majorProgressions
        let patternCount = UInt64(patterns.count)
        let patternIndex = seed % patternCount
        let chords = patterns[Int(patternIndex)].enumerated().map { bar, step in
            Arrangement.ChordEvent(
                chord: key.chord(at: step.degree, quality: step.quality, alteration: step.alteration),
                startBeat: Double(bar) * barDuration,
                durationInBeats: barDuration
            )
        }

        // On each pass through the progression list, rotate the groove assigned to each pattern.
        let groove = grooves[Int((patternIndex + seed / patternCount) % UInt64(grooves.count))]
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

        let root = bar.chord.root.chromaticIndex
        let chordTones = bar.chord.quality.voicingIntervals
        switch part {
        case .drums:
            let kicks = hits(.drum(.kick), at: groove.kickBeats, duration: 0.125)
            let snares = hits(.drum(.snare), at: [1, 3], duration: 0.125)
            let hats = hits(.drum(.closedHiHat), at: [0, 0.5, 1, 1.5, 2, 2.5, 3, 3.5], duration: 0.125)
            return (kicks + snares + hats).sorted { $0.startBeat < $1.startBeat }
        case .bass:
            let bassRoot = UInt8(36 + root) // C2–B2
            return hits(.pitched(midiNumber: bassRoot), at: groove.bassBeats, duration: 0.5)
        case .rhythmGuitar:
            // For larger chords, keep the color tones and seventh in a four-note strum.
            var voicing = chordTones
            if voicing.count > 4 { voicing.removeAll { $0 == 7 } }
            if voicing.count > 4 { voicing.removeAll { $0 == 14 } }
            // Keep extensions above the chord and lower the voicing when it gets too high.
            let base = 48 + root
            let guitarRoot = base + voicing.last! > 74 ? base - 12 : base
            return groove.guitarBeats.flatMap { beat in
                voicing.map { interval in
                    .init(sound: .pitched(midiNumber: UInt8(guitarRoot + interval)),
                          startBeat: bar.startBeat + beat, durationInBeats: 0.5)
                }
            }
        case .leadGuitar:
            let leadRoot = 64 + (root + 8) % 12 // E4–D♯5
            return groove.leadPhrase.map { note in
                .init(sound: .pitched(midiNumber: UInt8(leadRoot + chordTones[note.tone])),
                      startBeat: bar.startBeat + note.beat, durationInBeats: note.duration)
            }
        case .keys:
            // Invert chords into G3–F♯4 so the piano stays below the lead melody.
            let pitches = Set(chordTones.map { UInt8(55 + (root + $0 + 5) % 12) }).sorted()
            return [0.0, 2.0].flatMap { beat in
                pitches.map { pitch in
                    .init(sound: .pitched(midiNumber: pitch), startBeat: bar.startBeat + beat, durationInBeats: 1.5)
                }
            }
        }
    }
}
