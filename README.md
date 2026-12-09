# Hailmary

[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue.svg)](LICENSE)

**Hailmary is an experimental, source-first AMD/RDNA2 compatibility-layer project focused on careful GTA VI testing on Windows.** The current hardware target is the Radeon RX 6600 XT 8 GB.

> **Project status: experimental.** This repository does not currently publish a verified, ready-to-run binary release. The active combined candidate is still awaiting a Windows build and real-game validation. Do not treat source archives as installable releases.

## Security and downloads

See [Security, file integrity and build provenance](SECURITY.md) for the source-review scope, SHA-256 guidance, SmartScreen explanation and the checks we plan to publish with future binaries.

## What this project is doing

Hailmary maintains a focused testing branch of the `larp` compatibility layer. The goal is to evaluate upstream GPU, memory, shader and stability improvements against a known baseline, while keeping changes traceable and easy to A/B test.

The current work is based on the community `larp` codebase and incorporates selected work from upstream forks. It is not an official product and is not affiliated with the game's developer or publisher. This repository contains no game files or copyrighted game assets; users must supply their own legally obtained game files.

## Current candidate

**[Sousa FULL-3 + selected LarpCity copy-packing port](https://github.com/BIGHUBBER/Hailmary/tree/feat/hailmary-sousa-full3-larpcity13)**

- **Base:** Hailmary `feat/rx6600xt-optimization`
- **Candidate branch:** `feat/hailmary-sousa-full3-larpcity13`
- **Review:** [Draft PR #2](https://github.com/BIGHUBBER/Hailmary/pull/2)
- **Status:** source integration complete; Windows build, CI and RX 6600 XT gameplay validation still required.
- **Build instructions:** [Complete build and installation guide](https://github.com/BIGHUBBER/Hailmary/blob/feat/hailmary-sousa-full3-larpcity13/docs/hailmary-test-build.md) — clearly separates compiling the source from assembling a complete runtime package.
- **Engineering notes:** [What was ported and why](https://github.com/BIGHUBBER/Hailmary/blob/feat/hailmary-sousa-full3-larpcity13/docs/hailmary-rdna2-combined-port.md)
- **Changelog:** [Candidate change history](https://github.com/BIGHUBBER/Hailmary/blob/feat/hailmary-sousa-full3-larpcity13/CHANGELOG.md)
- **Release policy:** [Validation checklist and release requirements](https://github.com/BIGHUBBER/Hailmary/blob/feat/hailmary-sousa-full3-larpcity13/docs/releases.md)

The candidate layers SousaTrashBin's `v1.2.4-amd-full-3` source delta onto the Hailmary baseline and selectively adds LarpCity's small-copy heap packing feature. It retains Hailmary's 8 GB spare-texture-heap policy, geometry copy-queue ordering change and read-only GPU memory capture tool.

## Testing policy

Hailmary does not label a change as faster or stable based only on source review or upstream benchmarks. Candidate builds must be compiled, tested on the target hardware, and compared using matched settings and repeatable routes. Results should include native/rendered FPS, frame-generation FPS, frame-time behaviour, memory use, visual quality and crash/stability notes.

Until the candidate clears those checks, keep a known-good build untouched and test from a duplicate runtime folder. The build and test guide is linked above.

## Releases

There is **no verified binary release for the current candidate yet**. The branch ZIP is source code for developers/testers, not a ready-to-run package. A release should only be published after the build is reproducible and the target-hardware test results are documented.

## License and upstream credits

This project retains the upstream licensing and attribution required by the source code. See [LICENSE](LICENSE) and the upstream project history. Hailmary is an independent community fork; it is not endorsed by SousaTrashBin, LarpCity, or the game's publisher.
