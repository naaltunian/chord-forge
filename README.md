# Chord Forge

Chord Forge is an iPhone practice app for playing along with generated backing tracks. See the [product spec](docs/product-spec.md) for the planned practice flow.

## Run the practice screen

Open `ChordForge.xcodeproj` in Xcode, choose an iPhone simulator running iOS 17 or later, and run the ChordForge scheme.

To build for the simulator from the command line with full Xcode selected:

```sh
xcodebuild -project ChordForge.xcodeproj -scheme ChordForge -destination 'generic/platform=iOS Simulator' -derivedDataPath DerivedData build
```

The practice screen generates a four-bar E minor rock arrangement at 100 BPM. The displayed chords and selected parts come from the same arrangement. The instrument toggles control which note tracks are generated. Audio playback is the next milestone.

## Check the arrangement generator

Run the platform-independent checks with the Swift command-line tools:

```sh
mkdir -p DerivedData
swiftc -module-cache-path DerivedData/ModuleCache ChordForge/Music/*.swift Tests/ArrangementChecks.swift -o DerivedData/arrangement-checks
DerivedData/arrangement-checks
```
