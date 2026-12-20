# Chord Forge

Chord Forge is an iPhone practice app for playing along with generated backing tracks. See the [product spec](docs/product-spec.md) for the planned practice flow.

## Run the practice screen

Open `ChordForge.xcodeproj` in Xcode, choose an iPhone simulator running iOS 17 or later, and run the ChordForge scheme.

To build for the simulator from the command line with full Xcode selected:

```sh
xcodebuild -project ChordForge.xcodeproj -scheme ChordForge -destination 'generic/platform=iOS Simulator' -derivedDataPath DerivedData build
```

The practice screen generates a four-bar Rock or Punk arrangement in any of the 12 major or 12 minor keys. Type an exact tempo in the BPM box and tap Done, drag the slider, or use the stepper for 1 BPM adjustments. The range is 40 to 220 BPM and the default is 100 BPM. Regenerate cycles through 12 Rock or 8 Punk progressions per key and rotates grooves on each pass. Punk uses power chords, distorted rhythm guitar, driving eighth-note bass, and three groove patterns. Rock progressions use 25 chord qualities, including power chords, suspended chords, seventh chords, and extensions through thirteenths. Choose Off, 1 bar, or 2 bars for the count-in (one bar by default). On Play, audible beat cues and a visual count-in precede the backing track at the selected BPM. The count-in occurs once per start, then the loop plays continuously with the chord highlight. Stop, Regenerate, and changing the genre, key, tempo, or instruments return playback to bar one.

The app uses AVFoundation to render and loop bundled recordings of an acoustic drum kit, electric bass, clean and overdriven rhythm guitar, overdriven lead guitar, and upright piano. All five parts can be enabled independently. Playback works offline and requires no third-party runtime libraries. See the [sample credits and licenses](ChordForge/Samples/Sources.md) for sources and redistribution terms.

## Check the arrangement generator

Run the platform-independent checks with the Swift command-line tools:

```sh
mkdir -p DerivedData
swiftc -module-cache-path DerivedData/ModuleCache ChordForge/Music/*.swift Tests/ArrangementChecks.swift -o DerivedData/arrangement-checks
DerivedData/arrangement-checks
```

## Check sample playback

From the repository root on macOS, render the bundled samples and check count-in timing, loop timing, transposition, mix levels, and instrument omission:

```sh
mkdir -p DerivedData
swiftc -module-cache-path DerivedData/ModuleCache ChordForge/Music/*.swift ChordForge/Playback/SampleLoopRenderer.swift Tests/PlaybackChecks.swift -o DerivedData/playback-checks
DerivedData/playback-checks
```

Pass a path ending in `.wav` to `playback-checks` to save two repeats of the E minor mix for listening.
