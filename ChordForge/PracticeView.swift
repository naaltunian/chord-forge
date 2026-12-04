import AVFoundation
import SwiftUI

struct PracticeView: View {
    @State private var enabledParts = Set(InstrumentPart.allCases)
    @State private var tonicIndex = 4
    @State private var mode = MusicalKey.Mode.minor
    @State private var seed: UInt64 = 0
    @State private var transport = PracticeTransport()
    @State private var showingCredits = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let arrangement = RockArrangementGenerator.generate(
            key: MusicalKey(tonic: mode.tonics[tonicIndex], mode: mode),
            tempoBPM: 100,
            parts: enabledParts,
            seed: seed
        )

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Text("Rock · \(arrangement.tempoBPM) BPM")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.secondary)

                    keyControls

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Chord progression")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)

                        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !transport.isPlaying)) { _ in
                            chordGrid(arrangement, currentBeat: transport.currentBeat)
                        }
                    }

                    let controls = dynamicTypeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(alignment: .leading))
                        : AnyLayout(HStackLayout())
                    controls {
                        Button("Play", systemImage: "play.fill") { transport.play(arrangement) }
                            .buttonStyle(.borderedProminent)
                            .disabled(transport.isPlaying || arrangement.tracks.isEmpty)
                        Button("Stop", systemImage: "stop.fill") { transport.stop() }
                            .buttonStyle(.bordered)
                            .disabled(!transport.isPlaying)
                        Button("Regenerate", systemImage: "arrow.clockwise") {
                            transport.stop()
                            seed &+= 1
                        }
                        .buttonStyle(.bordered)
                    }
                    if let error = transport.playbackError {
                        Text(error)
                            .foregroundStyle(.red)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Backing instruments")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)

                        VStack(spacing: 0) {
                            ForEach(InstrumentPart.allCases, id: \.self) { part in
                                if part != InstrumentPart.allCases.first { Divider() }
                                Toggle(MusicLabels.partName(part), isOn: isEnabled(part))
                                    .padding(12)
                            }
                        }
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .frame(maxWidth: 480, alignment: .leading)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle("Chord Forge")
            .toolbar {
                Button("Sound credits", systemImage: "info.circle") { showingCredits = true }
            }
        }
        .onChange(of: arrangement) { transport.stop() }
        .onDisappear { transport.stop() }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { notification in
            if notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt == AVAudioSession.InterruptionType.began.rawValue {
                transport.stop()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .AVAudioEngineConfigurationChange)) { _ in
            transport.stop()
        }
        .sheet(isPresented: $showingCredits) { soundCredits }
    }

    private var keyControls: some View {
        HStack {
            Picker("Tonic", selection: $tonicIndex) {
                ForEach(mode.tonics, id: \.chromaticIndex) { tonic in
                    Text(MusicLabels.pitchName(tonic)).tag(tonic.chromaticIndex)
                }
            }
            .pickerStyle(.menu)
            .buttonStyle(.bordered)
            .accessibilityLabel("Practice key")

            Picker("Mode", selection: $mode) {
                ForEach(MusicalKey.Mode.allCases, id: \.self) { mode in
                    Text(MusicLabels.modeName(mode)).tag(mode)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private func chordGrid(_ arrangement: Arrangement, currentBeat: Double) -> some View {
        let columnCount = dynamicTypeSize.isAccessibilitySize ? 2 : 4
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: columnCount)) {
            ForEach(arrangement.chords.indices, id: \.self) { index in
                let event = arrangement.chords[index]
                let isCurrent = event.startBeat <= currentBeat && currentBeat < event.startBeat + event.durationInBeats
                VStack(spacing: 4) {
                    Text(MusicLabels.chordSymbol(event.chord))
                        .font(.title2.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text("Bar \(index + 1)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 64)
                .padding(.vertical, 8)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    if isCurrent {
                        RoundedRectangle(cornerRadius: 12).strokeBorder(Color.accentColor, lineWidth: 2)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Bar \(index + 1), \(MusicLabels.spokenChord(event.chord))")
                .accessibilityAddTraits(isCurrent ? .isSelected : [])
            }
        }
    }

    private var soundCredits: some View {
        NavigationStack {
            Form {
                Section("Drums") {
                    Text("Drum samples provided by DrumGizmo.org.")
                    Text("Lars Muldjord’s MuldjordKit, assembled in stereo for FreePats by Roberto. Chord Forge trimmed the hits, adjusted their levels, and converted them to WAV.")
                    Link("FreePats drum kit", destination: URL(string: "https://freepats.zenvoid.org/Percussion/acoustic-drum-kit.html")!)
                    Link("CC BY 4.0", destination: URL(string: "https://creativecommons.org/licenses/by/4.0/")!)
                }
                Section("Bass, guitars, and keys") {
                    Text("Picked Bass YR by Andrea Biasior, clean and overdriven FSBS Electric Guitar from FreePats, and Meta Piano from Meta’s Creative Audio team.")
                    Link("CC0 1.0", destination: URL(string: "https://creativecommons.org/publicdomain/zero/1.0/")!)
                }
            }
            .navigationTitle("Sound credits")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Done") { showingCredits = false }
            }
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
