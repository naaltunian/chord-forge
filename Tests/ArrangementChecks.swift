@main
struct ArrangementChecks {
    static func main() {
        let eMinor = MusicalKey(tonic: PitchClass(.e), mode: .minor)
        let aMinor = MusicalKey(tonic: PitchClass(.a), mode: .minor)
        let allParts = Set(InstrumentPart.allCases)

        let original = RockArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: allParts, seed: 0)
        let repeated = RockArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: allParts, seed: 0)
        let variation = RockArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: allParts, seed: 1)
        let transposed = RockArrangementGenerator.generate(key: aMinor, tempoBPM: 100, parts: allParts, seed: 0)
        let noBass = RockArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: [.drums, .rhythmGuitar], seed: 0)
        let noParts = RockArrangementGenerator.generate(key: eMinor, tempoBPM: 100, parts: [], seed: 0)

        precondition(original == repeated, "The same inputs and seed should reproduce the arrangement")
        precondition(original.tracks.map(\.part) == [.drums, .bass, .rhythmGuitar], "All prototype parts should be present")
        precondition(variation.tracks != original.tracks, "The second seed should select a different groove")
        precondition(noBass.tracks == original.tracks.filter { $0.part != .bass }, "Omitting bass should preserve the other parts")
        precondition(noParts.tracks.isEmpty && noParts.chords == original.chords, "Chords should be available with no instruments")

        precondition(original.chords.map { MusicLabels.chordSymbol($0.chord) } == ["Em", "C", "G", "D"])
        precondition(transposed.chords.map { MusicLabels.chordSymbol($0.chord) } == ["Am", "F", "C", "G"])
        assertPitches(in: original, part: .bass, at: 0, equal: [40])
        assertPitches(in: transposed, part: .bass, at: 0, equal: [45])
        assertPitches(in: original, part: .rhythmGuitar, at: 0, equal: [52, 55, 59])
        assertPitches(in: transposed, part: .rhythmGuitar, at: 0, equal: [57, 60, 64])
        assertPitches(in: original, part: .rhythmGuitar, at: 4, equal: [48, 52, 55])
        assertPitches(in: transposed, part: .rhythmGuitar, at: 4, equal: [53, 57, 60])

        let fSharpMajor = MusicalKey(tonic: PitchClass(.f, accidental: 1), mode: .major)
        precondition(MusicLabels.chordSymbol(fSharpMajor.chord(at: .seventh)) == "E♯dim")
        let bFlatMinor = MusicalKey(tonic: PitchClass(.b, accidental: -1), mode: .minor)
        precondition(MusicLabels.chordSymbol(bFlatMinor.chord(at: .sixth)) == "G♭")
        precondition(MusicLabels.spokenChord(bFlatMinor.chord(at: .tonic)) == "B flat minor")

        for arrangement in [original, variation, transposed, noBass, noParts] {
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

        print("Arrangement checks passed")
    }

    private static func assertPitches(in arrangement: Arrangement, part: InstrumentPart, at beat: Double, equal notes: [UInt8]) {
        let sounds = arrangement.tracks.first { $0.part == part }?.notes
            .filter { $0.startBeat == beat }
            .map(\.sound)
        precondition(sounds == notes.map { .pitched(midiNumber: $0) }, "Unexpected pitches for \(part) at beat \(beat)")
    }
}
