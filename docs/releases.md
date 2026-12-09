# Hailmary release status and checklist

## Current status

**No verified binary release is published for the current combined RX 6600 XT candidate.**

The active work is on [`feat/hailmary-sousa-full3-larpcity13`](https://github.com/BIGHUBBER/Hailmary/tree/feat/hailmary-sousa-full3-larpcity13), reviewed in [Draft PR #2](https://github.com/BIGHUBBER/Hailmary/pull/2). The branch ZIP is source code for developers/testers; it is not a complete runtime package and should not be presented as a ready-to-run download.

## Security and provenance

Follow the repository's [Security, file integrity and build provenance policy](../SECURITY.md). Publish SHA-256 hashes generated from the final uploaded EXE and package. Clearly distinguish hashes for upstream runtime files from hashes for Hailmary-built files. Where feasible, attach a GitHub artifact attestation tied to the source commit and build workflow; an attestation documents provenance but is not a guarantee that software is secure.

## Before publishing a test release

- [ ] Windows GitHub Actions checks pass for the exact candidate commit.
- [ ] `cargo test --workspace` passes.
- [ ] `cargo check --workspace --features diagnostics` passes.
- [ ] `cargo build --release -p larp` completes successfully on Windows.
- [ ] DXC replacement-shader output is present in `target\\shader-replace\\`.
- [ ] A packaged runtime contains the matching `larp.exe` and complete `bin\\shader-replace\\` output.
- [ ] A clean launch succeeds from a duplicate runtime folder.
- [ ] RX 6600 XT gameplay tests are completed against the known-good Sousa FULL-2 baseline.
- [ ] The results, GPU/driver, settings, scenes, frame-time behaviour and known issues are recorded.
- [ ] SHA-256 hashes are published for every downloadable archive and executable.

## Release notes should state

| Field | What to include |
|---|---|
| Build identity | Version/date, branch and full source commit |
| Channel | Experimental test, not stable |
| Target | GPU family, VRAM class, operating system |
| Changes | Concise user-facing highlights and upstream source credits |
| Cache impact | `NONE`, `PARTIAL` or `FULL`, with first-launch behaviour explained |
| Package contents | Full runtime or update-only package; list what is included |
| Validation | Exact tests completed and hardware/driver used |
| Known issues | Crashes, visual defects, performance regressions and untested areas |
| Checksums | SHA-256 for each asset |

## Cache impact for the current combined candidate

**FULL shader-translator cache change.** The candidate refreshes LARP-owned shader translation buckets on first run after detecting the new translator identity. Users should keep the existing cache folder and let the runtime refresh the relevant entries automatically. The Cargo build script separately compiles replacement HLSL with DXC into `target\\shader-replace\\`; the complete output must be included in the runtime package as `bin\\shader-replace\\`.

See the [combined candidate build and test guide](hailmary-test-build.md) and [engineering notes](hailmary-rdna2-combined-port.md).
