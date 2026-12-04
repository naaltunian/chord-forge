# Chord Forge repository guidance

## Product

- Chord Forge is an iPhone practice app that generates backing tracks from a key, genre, and selected instruments, and shows the chord progression during playback.
- Read [the product spec](docs/product-spec.md), which links to the current spec in the Chord Forge Space, before changing generation, playback, or the practice flow. Treat proposed defaults as working assumptions and record product decisions in the Space when they change. If the Space is unavailable, report the access gap and use the available requirements for work that can proceed.
- Focus on iOS. Keep music rules independent of platform APIs where practical so they can be reused or ported later.

## Implementation

- Keep harmony, arrangement, playback, and UI responsibilities separate. Generate a structured arrangement in musical time and use it as the shared source for audio scheduling and chord display.
- Keep platform audio code at the playback boundary. Drive chord highlighting from the playback position so it stays aligned through looping and transport changes.
- Make generation reproducible given the same inputs and seed. Use pitch and chord types for musical logic and format labels separately.
- Keep the initial practice flow usable offline. Before bundling audio assets, verify that their licenses permit redistribution and record their sources and license terms.
- Prefer Apple frameworks where they meet the feature's needs. Explain material new dependencies and their tradeoffs in the change that introduces them.

## Verification

- Use the repository's documented build and test commands once an Xcode project exists. Report which checks ran and identify simulator or device behavior that remains unverified.
- When changing music rules, verify transposition, chord spelling, and beat positions with deterministic examples. When changing playback, check loop boundaries and chord display synchronization. Use an iPhone to verify audio behavior when available.
