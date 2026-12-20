enum MusicLabels {
    static func genreName(_ genre: MusicGenre) -> String {
        switch genre {
        case .rock: "Rock"
        case .punk: "Punk"
        }
    }

    static func partName(_ part: InstrumentPart) -> String {
        switch part {
        case .drums: "Drums"
        case .bass: "Bass"
        case .rhythmGuitar: "Rhythm guitar"
        case .leadGuitar: "Lead guitar"
        case .keys: "Keys"
        }
    }

    static func modeName(_ mode: MusicalKey.Mode) -> String {
        mode == .major ? "Major" : "Minor"
    }

    static func chordSymbol(_ chord: Chord) -> String {
        pitchName(chord.root) + qualityLabel(chord.quality).symbol
    }

    static func spokenChord(_ chord: Chord) -> String {
        "\(pitchName(chord.root, spoken: true)) \(qualityLabel(chord.quality).spoken)"
    }

    private static func qualityLabel(_ quality: Chord.Quality) -> (symbol: String, spoken: String) {
        switch quality {
        case .major: ("", "major")
        case .minor: ("m", "minor")
        case .power: ("5", "power chord")
        case .diminished: ("dim", "diminished")
        case .augmented: ("aug", "augmented")
        case .suspendedSecond: ("sus2", "suspended second")
        case .suspendedFourth: ("sus4", "suspended fourth")
        case .sixth: ("6", "major sixth")
        case .minorSixth: ("m6", "minor sixth")
        case .addedNinth: ("add9", "add nine")
        case .minorAddedNinth: ("m(add9)", "minor add nine")
        case .dominantSeventh: ("7", "dominant seventh")
        case .majorSeventh: ("maj7", "major seventh")
        case .minorSeventh: ("m7", "minor seventh")
        case .minorMajorSeventh: ("m(maj7)", "minor major seventh")
        case .halfDiminishedSeventh: ("m7♭5", "half diminished seventh")
        case .diminishedSeventh: ("dim7", "diminished seventh")
        case .suspendedDominantSeventh: ("7sus4", "dominant seventh suspended fourth")
        case .dominantNinth: ("9", "dominant ninth")
        case .majorNinth: ("maj9", "major ninth")
        case .minorNinth: ("m9", "minor ninth")
        case .dominantEleventh: ("11", "dominant eleventh")
        case .dominantThirteenth: ("13", "dominant thirteenth")
        case .dominantFlatNinth: ("7♭9", "dominant seventh flat nine")
        case .dominantSharpNinth: ("7♯9", "dominant seventh sharp nine")
        }
    }

    static func pitchName(_ pitch: PitchClass, spoken: Bool = false) -> String {
        let letter = ["C", "D", "E", "F", "G", "A", "B"][pitch.letter.rawValue]
        let sharp = spoken ? " sharp" : "♯"
        let flat = spoken ? " flat" : "♭"
        return letter + String(repeating: pitch.accidental < 0 ? flat : sharp, count: abs(pitch.accidental))
    }
}
