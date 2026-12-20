@main
struct ArrangementChecks {
    static func main() {
        let eMinor = MusicalKey(tonic: PitchClass(.e), mode: .minor)
        let aMinor = MusicalKey(tonic: PitchClass(.a), mode: .minor)
        let allParts = Set(InstrumentPart.allCases)

        let original = ArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: allParts, seed: 0)
        let repeated = ArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: allParts, seed: 0)
        let variation = ArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: allParts, seed: 1)
        let transposed = ArrangementGenerator.generate(key: aMinor, tempoBPM: 100, parts: allParts, seed: 0)
        let noParts = ArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: [], seed: 0)

        precondition(original == repeated, "The same inputs and seed should reproduce the arrangement")
        precondition(original.tracks.map(\.part) == [.drums, .bass, .rhythmGuitar, .leadGuitar, .keys])
        precondition(variation.tracks != original.tracks, "The second seed should select a different groove")
        for part in allParts {
            let withoutPart = ArrangementGenerator.generate(
                key: eMinor, tempoBPM: 100, parts: allParts.subtracting([part]), seed: 0
            )
            precondition(withoutPart.tracks == original.tracks.filter { $0.part != part })
            precondition(withoutPart.chords == original.chords)
        }
        precondition(noParts.tracks.isEmpty && noParts.chords == original.chords, "Chords should be available with no instruments")

        precondition(original.chords.map { MusicLabels.chordSymbol($0.chord) } == ["Em", "C", "G", "D"])
        precondition(transposed.chords.map { MusicLabels.chordSymbol($0.chord) } == ["Am", "F", "C", "G"])
        precondition(variation.chords.map { MusicLabels.chordSymbol($0.chord) } == ["Em", "Am", "C", "B7"])
        assertPitches(in: original, part: .bass, at: 0, equal: [40])
        assertPitches(in: transposed, part: .bass, at: 0, equal: [45])
        assertPitches(in: original, part: .rhythmGuitar, at: 0, equal: [52, 55, 59])
        assertPitches(in: transposed, part: .rhythmGuitar, at: 0, equal: [57, 60, 64])
        assertPitches(in: original, part: .rhythmGuitar, at: 4, equal: [48, 52, 55])
        assertPitches(in: transposed, part: .rhythmGuitar, at: 4, equal: [53, 57, 60])
        assertPitches(in: original, part: .leadGuitar, at: 1.5, equal: [71])
        assertPitches(in: transposed, part: .leadGuitar, at: 1.5, equal: [76])
        assertPitches(in: original, part: .leadGuitar, at: 2, equal: [67])
        assertPitches(in: variation, part: .leadGuitar, at: 1, equal: [64])
        assertPitches(in: original, part: .keys, at: 0, equal: [55, 59, 64])
        assertPitches(in: transposed, part: .keys, at: 0, equal: [57, 60, 64])
        assertPitches(in: transposed, part: .keys, at: 2, equal: [57, 60, 64])

        let fSharpMajor = MusicalKey(tonic: PitchClass(.f, accidental: 1), mode: .major)
        precondition(MusicLabels.chordSymbol(fSharpMajor.chord(at: .seventh)) == "E♯dim")
        let bFlatMinor = MusicalKey(tonic: PitchClass(.b, accidental: -1), mode: .minor)
        precondition(MusicLabels.chordSymbol(bFlatMinor.chord(at: .sixth)) == "G♭")
        precondition(MusicLabels.spokenChord(bFlatMinor.chord(at: .tonic)) == "B flat minor")
        let aMinorCadence = ArrangementGenerator.generate(key: aMinor, tempoBPM: 100, parts: allParts, seed: 2)
        precondition(aMinorCadence.chords.map { MusicLabels.chordSymbol($0.chord) } == ["Am7", "Dm7", "Bm7♭5", "E7♭9"])
        assertPitches(in: aMinorCadence, part: .keys, at: 12, equal: [56, 59, 62, 64, 65])
        assertPitches(in: aMinorCadence, part: .rhythmGuitar, at: 12, equal: [52, 56, 62, 65])

        let raisedLeadingTone = ArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: allParts, seed: 9)
        precondition(raisedLeadingTone.chords.map { MusicLabels.chordSymbol($0.chord) } == ["Em", "Am", "D♯dim7", "Em"])
        let sameProgressionNewGroove = ArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: allParts, seed: 12)
        precondition(sameProgressionNewGroove.chords == original.chords)
        precondition(sameProgressionNewGroove.tracks != original.tracks)

        for arrangement in [original, variation, transposed, noParts, aMinorCadence, raisedLeadingTone] {
            checkTiming(arrangement)
        }
        checkAllKeys(parts: allParts)
        checkPunk(parts: allParts)
        print("Arrangement checks passed")
    }

    private static func checkPunk(parts: Set<InstrumentPart>) {
        let key = MusicalKey(tonic: PitchClass(.e), mode: .minor)
        let punk = ArrangementGenerator.generate(key: key, tempoBPM: 100, parts: parts, seed: 0, genre: .punk)
        let rock = ArrangementGenerator.generate(key: key, tempoBPM: 100, parts: parts, seed: 0)
        precondition(punk.genre == .punk && rock.genre == .rock)
        precondition(punk.chords.map { MusicLabels.chordSymbol($0.chord) } == ["E5", "C5", "G5", "D5"])
        assertPitches(in: punk, part: .rhythmGuitar, at: 0, equal: [40, 47, 52])
        assertPitches(in: punk, part: .rhythmGuitar, at: 0.5, equal: [40, 47, 52])
        assertPitches(in: punk, part: .bass, at: 0.5, equal: [40])
        precondition(punk.tracks.map { $0.notes } != rock.tracks.map { $0.notes })

        let expectedKickBeats = [0.0, 1.5, 2, 2.5]
        let drumNotes = punk.tracks.first { $0.part == .drums }!.notes
        precondition(drumNotes.filter { $0.sound == .drum(.kick) && $0.startBeat < 4 }.map(\.startBeat) == expectedKickBeats)
        for part in parts {
            let omitted = ArrangementGenerator.generate(key: key, tempoBPM: 100, parts: parts.subtracting([part]), seed: 0, genre: .punk)
            precondition(omitted.tracks == punk.tracks.filter { $0.part != part })
            precondition(omitted.chords == punk.chords)
        }

        for mode in MusicalKey.Mode.allCases {
            let referenceKey = MusicalKey(tonic: PitchClass(.c), mode: mode)
            for tonic in mode.tonics {
                let transposedKey = MusicalKey(tonic: tonic, mode: mode)
                var variations: Set<[String]> = []
                for seed in UInt64(0)..<8 {
                    let arrangement = ArrangementGenerator.generate(key: transposedKey, tempoBPM: 100, parts: parts, seed: seed, genre: .punk)
                    let reference = ArrangementGenerator.generate(key: referenceKey, tempoBPM: 100, parts: parts, seed: seed, genre: .punk)
                    checkTiming(arrangement)
                    precondition(variations.insert(arrangement.chords.map { MusicLabels.chordSymbol($0.chord) }).inserted)
                    for (event, baseline) in zip(arrangement.chords, reference.chords) {
                        precondition(event.chord.quality == .power)
                        precondition(event.chord.root.chromaticIndex == (baseline.chord.root.chromaticIndex + tonic.chromaticIndex) % 12)
                    }
                    let nextGroove = ArrangementGenerator.generate(key: transposedKey, tempoBPM: 100, parts: parts, seed: seed + 8, genre: .punk)
                    precondition(nextGroove.chords == arrangement.chords && nextGroove.tracks != arrangement.tracks)
                    precondition(arrangement == ArrangementGenerator.generate(key: transposedKey, tempoBPM: 100, parts: parts, seed: seed, genre: .punk))
                }
            }
        }
    }

    private static func checkAllKeys(parts: Set<InstrumentPart>) {
        var rootsByQuality: [Chord.Quality: Set<Int>] = [:]
        for mode in MusicalKey.Mode.allCases {
            precondition(mode.tonics.map(\.chromaticIndex) == Array(0..<12))
            let referenceKey = MusicalKey(tonic: PitchClass(.c), mode: mode)
            for tonic in mode.tonics {
                let key = MusicalKey(tonic: tonic, mode: mode)
                var progressions: Set<[String]> = []
                for seed in UInt64(0)..<12 {
                    let arrangement = ArrangementGenerator.generate(key: key, tempoBPM: 100, parts: parts, seed: seed)
                    let reference = ArrangementGenerator.generate(key: referenceKey, tempoBPM: 100, parts: parts, seed: seed)
                    checkTiming(arrangement)
                    let chordSymbols = arrangement.chords.map { MusicLabels.chordSymbol($0.chord) }
                    precondition(progressions.insert(chordSymbols).inserted, "Each variation should change the progression")
                    for (event, baseline) in zip(arrangement.chords, reference.chords) {
                        precondition(event.chord.quality == baseline.chord.quality)
                        let transposedRoot = (baseline.chord.root.chromaticIndex + tonic.chromaticIndex) % 12
                        precondition(event.chord.root.chromaticIndex == transposedRoot)
                        rootsByQuality[event.chord.quality, default: []].insert(event.chord.root.chromaticIndex)
                    }
                }
            }
        }
        for quality in Chord.Quality.allCases {
            precondition(rootsByQuality[quality] == Set(0..<12), "Every chord quality should occur in all 12 pitches")
        }
    }

    private static func checkTiming(_ arrangement: Arrangement) {
        precondition(arrangement.tempoBPM == 100 && arrangement.beatsPerBar == 4)
        precondition(arrangement.durationInBeats == 16)
        precondition(arrangement.chords.map(\.startBeat) == [0, 4, 8, 12])
        precondition(arrangement.chords.allSatisfy { $0.durationInBeats == 4 })
        for track in arrangement.tracks {
            let starts = track.notes.map(\.startBeat)
            precondition(starts == starts.sorted(), "Note events should be in beat order")
            precondition(track.notes.allSatisfy { note in
                note.startBeat >= 0 && note.durationInBeats > 0 &&
                note.startBeat + note.durationInBeats <= arrangement.durationInBeats
            }, "Note events should fit inside the loop")
        }
    }

    private static func assertPitches(in arrangement: Arrangement, part: InstrumentPart, at beat: Double, equal notes: [UInt8]) {
        let sounds = arrangement.tracks.first { $0.part == part }?.notes
            .filter { $0.startBeat == beat }
            .map(\.sound)
        precondition(sounds == notes.map { .pitched(midiNumber: $0) }, "Unexpected pitches for \(part) at beat \(beat)")
    }
}
