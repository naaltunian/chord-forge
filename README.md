# Chord Forge

Chord Forge is an iPhone practice app for playing along with generated backing tracks. See the [product spec](docs/product-spec.md) for the planned practice flow.

## Run the practice screen

Open `ChordForge.xcodeproj` in Xcode, choose an iPhone simulator running iOS 17 or later, and run the ChordForge scheme.

To build for the simulator from the command line with full Xcode selected:

```sh
xcodebuild -project ChordForge.xcodeproj -scheme ChordForge -destination 'generic/platform=iOS Simulator' -derivedDataPath DerivedData build
```

The first screen uses a fixed E minor progression and lets you toggle the three prototype instrument parts. The toggles update the screen's selection state. Track generation and audio playback are upcoming milestones.
