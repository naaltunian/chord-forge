struct PitchClass: Equatable {
    enum Letter: Int, CaseIterable {
        case c, d, e, f, g, a, b

        var naturalSemitone: Int {
            [0, 2, 4, 5, 7, 9, 11][rawValue]
        }
    }

    let letter: Letter
    let accidental: Int

    init(_ letter: Letter, accidental: Int = 0) {
        self.letter = letter
        self.accidental = accidental
    }

    var chromaticIndex: Int {
        let semitone = letter.naturalSemitone + accidental
        return (semitone % 12 + 12) % 12
    }
}

struct Chord: Equatable {
    enum Quality {
        case major, minor, diminished

        var thirdInterval: Int { self == .major ? 4 : 3 }
        var fifthInterval: Int { self == .diminished ? 6 : 7 }
    }

    let root: PitchClass
    let quality: Quality
}

struct MusicalKey: Equatable {
    enum Mode {
        case major, minor

        var scaleIntervals: [Int] {
            switch self {
            case .major: [0, 2, 4, 5, 7, 9, 11]
            case .minor: [0, 2, 3, 5, 7, 8, 10] // Natural minor
            }
        }
    }

    enum Degree: Int {
        case tonic, second, third, fourth, fifth, sixth, seventh
    }

    let tonic: PitchClass
    let mode: Mode

    func chord(at degree: Degree) -> Chord {
        let intervals = mode.scaleIntervals
        let index = degree.rawValue
        let rootInterval = intervals[index]
        let third = (intervals[(index + 2) % 7] - rootInterval + 12) % 12
        let fifth = (intervals[(index + 4) % 7] - rootInterval + 12) % 12

        let quality: Chord.Quality
        if fifth == 6 {
            quality = .diminished
        } else {
            quality = third == 4 ? .major : .minor
        }

        // Each scale degree advances a letter, even in keys that require accidentals.
        let letterIndex = tonic.letter.rawValue + index
        let letter = PitchClass.Letter.allCases[letterIndex % 7]
        let naturalSemitone = letter.naturalSemitone + (letterIndex / 7) * 12
        let rootSemitone = tonic.letter.naturalSemitone + tonic.accidental + rootInterval
        return Chord(root: PitchClass(letter, accidental: rootSemitone - naturalSemitone), quality: quality)
    }
}
