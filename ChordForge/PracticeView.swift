import AVFoundation
import SwiftUI

struct PracticeView: View {
    private static let tempoRange = 40...220
    private static let defaultTempo = 100

    @State private var enabledParts = Set(InstrumentPart.allCases)
    @State private var tonicIndex = 4
    @State private var mode = MusicalKey.Mode.minor
    @State private var genre = MusicGenre.rock
    @State private var tempoBPM = Self.defaultTempo
    @State private var tempoEntry = String(Self.defaultTempo)
    @State private var countInBars = 1
    @FocusState private var isEditingTempo: Bool
    @State private var seed: UInt64 = 0
    @State private var transport = PracticeTransport()
    @State private var showingCredits = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var tempoFieldWidth = 64.0

    private var selectedArrangement: Arrangement {
        ArrangementGenerator.generate(
            key: MusicalKey(tonic: mode.tonics[tonicIndex], mode: mode),
            tempoBPM: tempoBPM,
            parts: enabledParts,
            seed: seed,
            genre: genre
        )
    }

    var body: some View {
        let arrangement = selectedArrangement

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(spacing: 12) {
                        Picker("Genre", selection: $genre) {
                            ForEach(MusicGenre.allCases, id: \.self) { genre in
                                Text(MusicLabels.genreName(genre)).tag(genre)
                            }
                        }
                        .pickerStyle(.segmented)
                        keyControls
                        tempoControls
                        countInControls
                    }

                    TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !transport.isPlaying)) { _ in
                        progressionDisplay(arrangement, position: transport.position)
                    }

                    let controls = dynamicTypeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(alignment: .leading))
                        : AnyLayout(HStackLayout())
                    controls {
                        Button("Play", systemImage: "play.fill") {
                            applyTempoEntry()
                            transport.play(selectedArrangement, countInBars: countInBars)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(transport.isPlaying || arrangement.tracks.isEmpty)
                        Button("Stop", systemImage: "stop.fill") { transport.stop() }
                            .buttonStyle(.bordered)
                            .disabled(!transport.isPlaying)
                        Button("Regenerate", systemImage: "arrow.clockwise") {
                            applyTempoEntry()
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
        .onChange(of: tonicIndex) { transport.stop() }
        .onChange(of: mode) { transport.stop() }
        .onChange(of: genre) { transport.stop() }
        .onChange(of: enabledParts) { transport.stop() }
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

    private var tempoControls: some View {
        let sliderValue = Binding(get: { Double(tempoBPM) }, set: { setTempo(Int($0)) })
        let stepperValue = Binding(get: { tempoBPM }, set: setTempo)
        let sliderRange = Double(Self.tempoRange.lowerBound)...Double(Self.tempoRange.upperBound)
        return VStack(spacing: 4) {
            let controls = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading))
                : AnyLayout(HStackLayout())
            controls {
                HStack {
                    TextField("BPM", text: $tempoEntry)
                        .keyboardType(.numberPad)
                        .submitLabel(.done)
                        .textFieldStyle(.roundedBorder)
                        .multilineTextAlignment(.trailing)
                        .monospacedDigit()
                        .frame(width: tempoFieldWidth)
                        .focused($isEditingTempo)
                        .onSubmit(applyTempoEntry)
                        .accessibilityLabel("Tempo in beats per minute")
                    Text("BPM").accessibilityHidden(true)
                    if isEditingTempo {
                        Button("Done", action: applyTempoEntry)
                            .buttonStyle(.bordered)
                    }
                }
                Spacer(minLength: 0)
                Stepper("Tempo", value: stepperValue, in: Self.tempoRange)
                    .labelsHidden()
                    .accessibilityValue("\(tempoBPM) beats per minute")
            }
            Slider(value: sliderValue, in: sliderRange, step: 1) {
                Text("Tempo slider")
            }
            .accessibilityValue("\(tempoBPM) beats per minute")
        }
        .onChange(of: isEditingTempo) { _, isEditing in
            if !isEditing { applyTempoEntry() }
        }
    }

    private func applyTempoEntry() {
        let entry = tempoEntry.trimmingCharacters(in: .whitespacesAndNewlines)
        setTempo(Int(entry) ?? tempoBPM)
    }

    private func setTempo(_ requested: Int) {
        let tempo = min(max(requested, Self.tempoRange.lowerBound), Self.tempoRange.upperBound)
        if tempo != tempoBPM {
            transport.stop()
            tempoBPM = tempo
        }
        tempoEntry = String(tempo)
        isEditingTempo = false
    }

    private var countInControls: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout())
        return layout {
            Text("Count-in").font(.subheadline)
            Picker("Count-in", selection: $countInBars) {
                Text("Off").tag(0)
                Text("1 bar").tag(1)
                Text("2 bars").tag(2)
            }
            .pickerStyle(.segmented)
        }
    }

    private func progressionDisplay(_ arrangement: Arrangement, position: PlaybackPosition) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading))
                : AnyLayout(HStackLayout())
            layout {
                Text("Chord progression")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                if case .countIn(let beat, let total) = position {
                    Spacer(minLength: 0)
                    Text("Count-in \(beat)/\(total)")
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(Color.accentColor)
                        .accessibilityLabel("Count-in, beat \(beat) of \(total)")
                }
            }
            switch position {
            case .countIn:
                chordGrid(arrangement, currentBeat: nil)
            case .loop(let beat):
                chordGrid(arrangement, currentBeat: beat)
            }
        }
    }

    private func chordGrid(_ arrangement: Arrangement, currentBeat: Double?) -> some View {
        let columnCount = dynamicTypeSize.isAccessibilitySize ? 2 : 4
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: columnCount)) {
            ForEach(arrangement.chords.indices, id: \.self) { index in
                let event = arrangement.chords[index]
                let isCurrent = currentBeat.map { event.startBeat <= $0 && $0 < event.startBeat + event.durationInBeats } ?? false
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
