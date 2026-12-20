enum MusicGenre: CaseIterable {
    case rock, punk
}

enum InstrumentPart: CaseIterable {
    case drums, bass, rhythmGuitar, leadGuitar, keys
}

struct Arrangement: Equatable {
    struct ChordEvent: Equatable {
        let chord: Chord
        let startBeat: Double
        let durationInBeats: Double
    }

    struct NoteEvent: Equatable {
        enum Sound: Equatable {
            enum Drum {
                case kick, snare, closedHiHat
            }

            case pitched(midiNumber: UInt8)
            case drum(Drum)
        }

        let sound: Sound
        let startBeat: Double
        let durationInBeats: Double
    }

    struct Track: Equatable {
        let part: InstrumentPart
        let notes: [NoteEvent]
    }

    let key: MusicalKey
    let genre: MusicGenre
    let tempoBPM: Int
    let beatsPerBar: Int
    let durationInBeats: Double
    let chords: [ChordEvent]
    let tracks: [Track]
}
