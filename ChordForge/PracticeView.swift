import SwiftUI

struct PracticeView: View {
    @State private var enabledParts = Set(InstrumentPart.allCases)
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let arrangement = RockArrangementGenerator.generate(
            key: MusicalKey(tonic: PitchClass(.e), mode: .minor),
            tempoBPM: 100,
            parts: enabledParts,
            seed: 0
        )

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Text("\(MusicLabels.keyName(arrangement.key)) · Rock · \(arrangement.tempoBPM) BPM")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Chord progression")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)

                        let columnCount = dynamicTypeSize.isAccessibilitySize ? 2 : 4
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: columnCount)) {
                            ForEach(arrangement.chords.indices, id: \.self) { index in
                                let chord = arrangement.chords[index].chord
                                VStack(spacing: 4) {
                                    Text(MusicLabels.chordSymbol(chord))
                                        .font(.title2.weight(.semibold))
                                    Text("Bar \(index + 1)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity, minHeight: 64)
                                .padding(.vertical, 8)
                                .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("Bar \(index + 1), \(MusicLabels.spokenChord(chord))")
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Backing instruments")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)

                        VStack(spacing: 0) {
                            Toggle("Drums", isOn: isEnabled(.drums))
                                .padding(12)
                            Divider()
                            Toggle("Bass", isOn: isEnabled(.bass))
                                .padding(12)
                            Divider()
                            Toggle("Rhythm guitar", isOn: isEnabled(.rhythmGuitar))
                                .padding(12)
                        }
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .frame(maxWidth: 480, alignment: .leading)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("Chord Forge")
        }
    }

    private func isEnabled(_ part: InstrumentPart) -> Binding<Bool> {
        Binding(
            get: { enabledParts.contains(part) },
            set: { enabled in
                if enabled {
                    enabledParts.insert(part)
                } else {
                    enabledParts.remove(part)
                }
            }
        )
    }
}
