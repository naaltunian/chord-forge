# Chord Forge sample credits

Drum samples provided by DrumGizmo.org.

| Part | Recording and source | License |
| --- | --- | --- |
| Drums | [MuldjordKit](https://freepats.zenvoid.org/Percussion/acoustic-drum-kit.html) by Lars Muldjord, stereo version assembled by Roberto for FreePats (2020-10-18). [Source files](https://github.com/freepats/muldjordkit/tree/719fe72bc6693b94f1229674e202881145ab44ed). | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Redistribution and adaptation are allowed with attribution and a notice of changes. |
| Bass | [Picked Bass YR](https://freepats.zenvoid.org/ElectricGuitar/clean-electric-bass.html), Yamaha RBX recordings by Andrea Biasior (2019-09-30). [Source files](https://github.com/freepats/electric-bass-YR/tree/8dcb7ea9116f417273ef8c030d15e7b3aa654301). | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). |
| Rhythm guitar | [FSBS Electric Guitar Clean #1](https://freepats.zenvoid.org/ElectricGuitar/clean-electric-guitar.html), Fender bridge-pickup recordings from FreePats (2026-08-07). [Source files](https://github.com/freepats/electric-guitar-FSBS-clean/tree/192cf0d9bf2c4ba6ead8e3524ba3f78818e4fe91). | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). |

The bundled WAV files are trimmed and peak-normalized excerpts of the source FLAC recordings. Chord Forge fades the cropped tails and converts the files to 16-bit PCM at the original sample rate and channel count. At playback it pitch-shifts pitched recordings from nearby sampled notes, alternates the drum and guitar takes, and staggers guitar attacks to approximate a strum.

- Kick uses takes 16 and 20 from `samples/KdrumL`. Snare uses takes 32 and 43 from `samples/Snare1`. Closed hi-hat uses takes 12 and 19 from `samples/HihatClosed`.
- Bass uses `C.flac`, `C#.flac`, `D.flac`, `D#.flac`, and `E2.flac` from `samples/pick`, mapped to MIDI notes 36 through 40 according to the source SFZ.
- Guitar uses takes 01 and 02 of `C3_s2`, `D3_s3`, `E3_s3`, `G3_s4`, `B3_s5`, `C#4_s5`, `E4_s6`, and `G4_s6` from `samples/bridge`.
