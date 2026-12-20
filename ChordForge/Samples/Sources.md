# Chord Forge sample credits

Drum samples provided by DrumGizmo.org.

| Part | Recording and source | License |
| --- | --- | --- |
| Drums | [MuldjordKit](https://freepats.zenvoid.org/Percussion/acoustic-drum-kit.html) by Lars Muldjord, stereo version assembled by Roberto for FreePats (2020-10-18). [Source files](https://github.com/freepats/muldjordkit/tree/719fe72bc6693b94f1229674e202881145ab44ed). | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Redistribution and adaptation are allowed with attribution and a notice of changes. |
| Bass | [Picked Bass YR](https://freepats.zenvoid.org/ElectricGuitar/clean-electric-bass.html), Yamaha RBX recordings by Andrea Biasior (2019-09-30). [Source files](https://github.com/freepats/electric-bass-YR/tree/8dcb7ea9116f417273ef8c030d15e7b3aa654301). | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). |
| Rhythm guitar | [FSBS Electric Guitar Clean #1](https://freepats.zenvoid.org/ElectricGuitar/clean-electric-guitar.html), Fender bridge-pickup recordings from FreePats (2026-08-07). [Source files](https://github.com/freepats/electric-guitar-FSBS-clean/tree/192cf0d9bf2c4ba6ead8e3524ba3f78818e4fe91). | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). |
| Lead and Punk rhythm guitar | [FSBS Electric Guitar Distorted #1](https://freepats.zenvoid.org/ElectricGuitar/distorted-electric-guitar.html), overdriven Fender bridge-pickup recordings from FreePats. [Source files](https://github.com/freepats/electric-guitar-FSBS-dist1/tree/bbae17f0ad16f5edd7ec22178d181f3e3f6696fa). | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). |
| Keys | [Meta Piano](https://github.com/facebookincubator/Meta-open-sound/tree/514c926efecdb3c7812bf00eedf8e5c8d61dd681/systems/instruments/meta-piano), a felt-damped upright piano recorded by Meta’s Creative Audio team. | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). |

The bundled WAV files are trimmed and peak-normalized excerpts of the source FLAC recordings and piano Ogg files. Chord Forge fades the cropped tails and converts the files to 16-bit PCM at the original sample rate and channel count. At playback it pitch-shifts pitched recordings from nearby sampled notes, alternates the drum and guitar takes, and staggers rhythm-guitar attacks to approximate a strum.

- Kick uses takes 16 and 20 from `samples/KdrumL`. Snare uses takes 32 and 43 from `samples/Snare1`. Closed hi-hat uses takes 12 and 19 from `samples/HihatClosed`.
- Bass uses `C.flac`, `C#.flac`, `D.flac`, `D#.flac`, and `E2.flac` from `samples/pick`, mapped to MIDI notes 36 through 40 according to the source SFZ.
- Rhythm guitar uses takes 01 and 02 of `C3_s2`, `D3_s3`, `E3_s3`, `G3_s4`, `B3_s5`, `C#4_s5`, `E4_s6`, and `G4_s6` from `samples/bridge`.
- Lead guitar uses takes 01 and 02 of `E4_s6`, `G4_s6`, `B4_s6`, `C5_s6`, `D5_s6`, `F5_s6`, `G#5_s6`, and `A#5_s6` from `samples/bridge`.
- Punk rhythm guitar uses takes 01 and 02 of `E2_s1`, `F2_s1`, `A2_s2`, `C3_s2`, `D3_s3`, `E3_s3`, `G3_s4`, `B3_s5`, and `C#4_s5` from the same CC0 FSBS Electric Guitar Distorted #1 library as the lead guitar.
- Keys use velocity layers 02 and 03 of G3, A3, C4, D4, E4, and G4 from the Meta Piano `ogg` directory.
