enum MusicLabels {
    static func keyName(_ key: MusicalKey) -> String {
        "\(pitchName(key.tonic)) \(key.mode == .major ? "major" : "minor")"
    }

    static func chordSymbol(_ chord: Chord) -> String {
        let suffix: String
        switch chord.quality {
        case .major: suffix = ""
        case .minor: suffix = "m"
        case .diminished: suffix = "dim"
        }
        return pitchName(chord.root) + suffix
    }

    static func spokenChord(_ chord: Chord) -> String {
        let suffix: String
        switch chord.quality {
        case .major: suffix = "major"
        case .minor: suffix = "minor"
        case .diminished: suffix = "diminished"
        }
        return "\(pitchName(chord.root, spoken: true)) \(suffix)"
    }

    private static func pitchName(_ pitch: PitchClass, spoken: Bool = false) -> String {
        let letter = ["C", "D", "E", "F", "G", "A", "B"][pitch.letter.rawValue]
        let sharp = spoken ? " sharp" : "♯"
        let flat = spoken ? " flat" : "♭"
        return letter + String(repeating: pitch.accidental < 0 ? flat : sharp, count: abs(pitch.accidental))
    }
}
