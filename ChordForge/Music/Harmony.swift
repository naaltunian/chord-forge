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
    enum Quality: CaseIterable {
        case major, minor, power, diminished, augmented, suspendedSecond, suspendedFourth
        case sixth, minorSixth, addedNinth, minorAddedNinth
        case dominantSeventh, majorSeventh, minorSeventh, minorMajorSeventh
        case halfDiminishedSeventh, diminishedSeventh, suspendedDominantSeventh
        case dominantNinth, majorNinth, minorNinth, dominantEleventh, dominantThirteenth
        case dominantFlatNinth, dominantSharpNinth

        var intervals: [Int] {
            switch self {
            case .major: [0, 4, 7]
            case .minor: [0, 3, 7]
            case .power: [0, 7, 12]
            case .diminished: [0, 3, 6]
            case .augmented: [0, 4, 8]
            case .suspendedSecond: [0, 2, 7]
            case .suspendedFourth: [0, 5, 7]
            case .sixth: [0, 4, 7, 9]
            case .minorSixth: [0, 3, 7, 9]
            case .addedNinth: [0, 4, 7, 14]
            case .minorAddedNinth: [0, 3, 7, 14]
            case .dominantSeventh: [0, 4, 7, 10]
            case .majorSeventh: [0, 4, 7, 11]
            case .minorSeventh: [0, 3, 7, 10]
            case .minorMajorSeventh: [0, 3, 7, 11]
            case .halfDiminishedSeventh: [0, 3, 6, 10]
            case .diminishedSeventh: [0, 3, 6, 9]
            case .suspendedDominantSeventh: [0, 5, 7, 10]
            case .dominantNinth: [0, 4, 7, 10, 14]
            case .majorNinth: [0, 4, 7, 11, 14]
            case .minorNinth: [0, 3, 7, 10, 14]
            case .dominantEleventh: [0, 4, 7, 10, 14, 17]
            case .dominantThirteenth: [0, 4, 7, 10, 14, 21]
            case .dominantFlatNinth: [0, 4, 7, 10, 13]
            case .dominantSharpNinth: [0, 4, 7, 10, 15]
            }
        }

        // A dominant eleventh is voiced without the third to leave space for its eleventh.
        var voicingIntervals: [Int] {
            self == .dominantEleventh ? [0, 7, 10, 14, 17] : intervals
        }
    }

    let root: PitchClass
    let quality: Quality
}

struct MusicalKey: Equatable {
    enum Mode: CaseIterable {
        case major, minor

        var scaleIntervals: [Int] {
            switch self {
            case .major: [0, 2, 4, 5, 7, 9, 11]
            case .minor: [0, 2, 3, 5, 7, 8, 10] // Natural minor
            }
        }

        // Prefer conventional spellings that avoid unnecessarily complicated key signatures.
        var tonics: [PitchClass] {
            let common: [PitchClass] = [
                .init(.c), .init(.d, accidental: -1), .init(.d), .init(.e, accidental: -1),
                .init(.e), .init(.f), .init(.f, accidental: 1), .init(.g),
                .init(.a, accidental: -1), .init(.a), .init(.b, accidental: -1), .init(.b),
            ]
            guard self == .minor else { return common }
            var minor = common
            minor[1] = .init(.c, accidental: 1)
            minor[8] = .init(.g, accidental: 1)
            return minor
        }
    }

    enum Degree: Int {
        case tonic, second, third, fourth, fifth, sixth, seventh
    }

    let tonic: PitchClass
    let mode: Mode

    func chord(at degree: Degree, quality override: Chord.Quality? = nil, alteration: Int = 0) -> Chord {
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
        let rootSemitone = tonic.letter.naturalSemitone + tonic.accidental + rootInterval + alteration
        return Chord(root: PitchClass(letter, accidental: rootSemitone - naturalSemitone), quality: override ?? quality)
    }
}
