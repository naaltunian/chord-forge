import SwiftUI

struct PracticeView: View {
    @State private var drumsEnabled = true
    @State private var bassEnabled = true
    @State private var rhythmGuitarEnabled = true
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let chords = ["Em", "C", "G", "D"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Text("E minor · Rock · 100 BPM")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Chord progression")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)

                        let columnCount = dynamicTypeSize.isAccessibilitySize ? 2 : 4
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: columnCount)) {
                            ForEach(chords.indices, id: \.self) { index in
                                VStack(spacing: 4) {
                                    Text(chords[index])
                                        .font(.title2.weight(.semibold))
                                    Text("Bar \(index + 1)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity, minHeight: 64)
                                .padding(.vertical, 8)
                                .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("Bar \(index + 1), \(chords[index] == "Em" ? "E minor" : chords[index])")
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Backing instruments")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)

                        VStack(spacing: 0) {
                            Toggle("Drums", isOn: $drumsEnabled)
                                .padding(12)
                            Divider()
                            Toggle("Bass", isOn: $bassEnabled)
                                .padding(12)
                            Divider()
                            Toggle("Rhythm guitar", isOn: $rhythmGuitarEnabled)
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
}
