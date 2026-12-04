# Chord Forge

Chord Forge is an iPhone practice app for playing along with generated backing tracks. See the [product spec](docs/product-spec.md) for the planned practice flow.

## Run the practice screen

Open `ChordForge.xcodeproj` in Xcode, choose an iPhone simulator running iOS 17 or later, and run the ChordForge scheme.

To build for the simulator from the command line with full Xcode selected:

```sh
xcodebuild -project ChordForge.xcodeproj -scheme ChordForge -destination 'generic/platform=iOS Simulator' -derivedDataPath DerivedData build
```

The practice screen generates a four-bar rock arrangement at 100 BPM in E minor or A minor. Tap Play to hear the loop and follow the chord highlight. Stop returns to bar one. Changing the key or instruments stops playback so the next Play starts the new arrangement from bar one.

The app uses AVFoundation to render and loop bundled recordings of an acoustic drum kit, an electric bass, and a clean electric guitar. Playback works offline and requires no third-party runtime libraries. See the [sample credits and licenses](ChordForge/Samples/Sources.md) for sources and redistribution terms.

## Check the arrangement generator

Run the platform-independent checks with the Swift command-line tools:

```sh
mkdir -p DerivedData
swiftc -module-cache-path DerivedData/ModuleCache ChordForge/Music/*.swift Tests/ArrangementChecks.swift -o DerivedData/arrangement-checks
DerivedData/arrangement-checks
```

## Check sample playback

From the repository root on macOS, render the bundled samples and check loop timing, transposition, mix levels, and instrument omission:

```sh
mkdir -p DerivedData
swiftc -module-cache-path DerivedData/ModuleCache ChordForge/Music/*.swift ChordForge/Playback/SampleLoopRenderer.swift Tests/PlaybackChecks.swift -o DerivedData/playback-checks
DerivedData/playback-checks
```

Pass a path ending in `.wav` to `playback-checks` to save two repeats of the E minor mix for listening.
