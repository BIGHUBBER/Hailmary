# Hailmary — RX 6600 XT / RDNA2 test branch

[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue.svg)](LICENSE)

**A focused experimental `larp` source build for AMD RDNA2, currently centred on the Radeon RX 6600 XT 8 GB.**

<details>
<summary><strong>Current status — read before testing</strong></summary>

- Source integration is committed on this branch.
- Windows CI/build has **not** yet been verified for this exact candidate.
- No RX 6600 XT gameplay result is claimed for this combined build.
- No ready-to-run binary package has been published.
- Keep your known-good installation intact and test from a duplicate folder.

</details>

## Current candidate

| Item | Value |
|---|---|
| Branch | `feat/hailmary-sousa-full3-larpcity13` |
| Core source integration commit | `f417aad9` |
| Base branch | `feat/rx6600xt-optimization` |
| Draft review | [PR #2](https://github.com/BIGHUBBER/Hailmary/pull/2) |
| Target hardware | AMD Radeon RX 6600 XT 8 GB (RDNA2) |
| Intended platform | Native Windows / D3D12 |
| Release status | Experimental source candidate — not a stable release |

## Documentation

- [Complete build and installation guide](docs/hailmary-test-build.md) — explains the source ZIP vs FULL runtime package, fresh setup, existing-runtime setup, build outputs, installation, cache behaviour and rollback.
- [Engineering port notes](docs/hailmary-rdna2-combined-port.md) — exactly what was imported, retained, and deliberately excluded.
- [Changelog](CHANGELOG.md) — candidate changes and validation status.
- [Release status and checklist](docs/releases.md) — requirements before any test package is published.

## Security and file verification

Read [SECURITY.md](SECURITY.md) before distributing or running a candidate build. It records what was source-reviewed, what SHA-256 can prove, why new Windows binaries can trigger SmartScreen, and what provenance evidence should accompany future releases.

## What this candidate combines

### 1. SousaTrashBin LARP AMD FULL-3

The candidate imports the exact source delta from SousaTrashBin's `v1.2.4-amd-full-3` line over the shared FULL-2 base. The 47-commit, 59-file delta brings GPU command-list and descriptor handling work, draw-path improvements, readback/fence and allocator fixes, shader-translator changes, SSR/thick-volume fixes, resource ABI checks, and loader/config hardening.

### 2. Selected LarpCity v1.3.0 AMD copy-packing feature

The candidate selectively ports the small-copy packing work from [LarpCity PR #3169](https://github.com/larpcity/larp/pull/3169):

- Packs eligible small buffer copies (up to 192 KiB) into fresh 256 KiB heaps.
- Uses 64 KiB placement alignment, allowing up to four 64 KiB allocations in one heap.
- Keeps each heap alive for as long as its placed resources need it.
- Relies on normal D3D12 default-heap initialization; Microsoft describes heaps as *almost always* zeroed, not absolutely guaranteed. Treat this as a correctness assumption to validate on the target driver/hardware.
- Auto-enables only on native Windows AMD adapters when the effective DXGI local-memory budget is below 10 GiB.
- `LARP_PACK_COPIES=0` disables the feature; `LARP_PACK_COPIES=1` forces it for controlled A/B testing.
- Allocation or placement failure falls back to the existing committed-allocation path.

The packer is integrated as a fallback alongside Hailmary's existing allocation paths; it does not replace the existing alias pool or bounded slabs.

### 3. Hailmary work retained

- 8 GB-aware spare texture-heap retention policy.
- Geometry map-only copy-queue ordering/wait change.
- Read-only GPU memory capture tooling.
- Existing owned-copy alias pool and bounded 16 MiB owned slab.
- Existing optional uploaded-copy slab path.

## What was intentionally left out

This is **not** a wholesale merge of the full LarpCity v1.3.0 AMD branch. Broad shader-cache/translator migration, frame-generation and host-device rewrites, input/mouse changes, and unrelated platform work were left out to keep the candidate focused and easier to validate.

See [the engineering notes](docs/hailmary-rdna2-combined-port.md) for the source-level integration details and trade-offs.

## Shader cache impact: FULL

Sousa FULL-3 changes shader-translator source files that contribute to the translator identity. On first launch, the runtime detects the changed identity and refreshes its LARP-owned shader translation buckets. Keep the existing cache folder; **do not manually delete it**. Incompatible pipeline blobs are not reused because the pipeline identity also changes.

The Cargo build script separately compiles the project's replacement HLSL shaders with DXC into `target\\shader-replace\\`. For the test runtime, replace the complete `bin\\shader-replace\\` folder with that generated output. This is separate from the game's runtime shader translation cache.

## Important: source ZIP vs runtime package

The Hailmary source ZIP is **not** a complete playable LARP folder. A fresh setup needs both the Hailmary source (to compile) and the [Sousa FULL-3 Windows FULL runtime package](https://github.com/SousaTrashBin/larp/releases/download/v1.2.4-amd-full-3/larp-v1.2.4-amd-full-3-windows-FULL.zip) (to supply launchers and packaged runtime components). Build Hailmary, then replace the runtime package's larp.exe and complete bin/shader-replace folder with the two outputs from your build. The guide covers first-time setup, existing runtime folders and already-compiled outputs.

## Build and test

Start with the [candidate build & test guide](docs/hailmary-test-build.md). In brief:

```powershell
cargo test --workspace
cargo check --workspace --features diagnostics
cargo build --release -p larp
```

The build requires a working Rust toolchain, Windows C++ build tools/SDK and DXC. The build guide explains how to create a separate test runtime and copy both `larp.exe` and the generated `shader-replace` folder.

## Validation checklist

| Check | Status |
|---|---|
| Source integration and review | Done |
| Windows GitHub Actions checks for this revision | Not verified |
| Workspace tests | Not run here |
| Release build on Windows | Not run here |
| Launch on RX 6600 XT | Pending |
| Matched gameplay comparison vs Sousa FULL-2 | Pending |
| A/B comparison with `LARP_PACK_COPIES=0` | Pending |

No performance improvement is claimed for Hailmary until matched tests on the target hardware support it. LarpCity's published PR measurements are upstream results, not Hailmary results.

## Test priorities

1. Confirm the candidate builds and launches before changing any settings.
2. Compare the same Series S profile, resolution, upscaler and frame-generation configuration used for the known-good baseline.
3. Record performance separately in lighter and dense city scenes.
4. Track frame-time spikes, stutter, texture pop-in/blur, visual artefacts, memory use and crashes.
5. Repeat the same candidate run with `LARP_PACK_COPIES=0` to isolate the small-copy packer's contribution.

Use the [test guide](docs/hailmary-test-build.md) for a repeatable procedure and reporting template.

## Upstream references and licensing

- [SousaTrashBin/larp](https://github.com/SousaTrashBin/larp) — FULL-3 source lineage.
- [LarpCity PR #3169](https://github.com/larpcity/larp/pull/3169) — small-copy packing proposal and upstream test notes.
- [VIctory](https://github.com/Marvisak/VIctory) — upstream compatibility-layer lineage.

This repository contains source code only, not game files or copyrighted game assets. It is not affiliated with or endorsed by the game's developer or publisher. See [LICENSE](LICENSE) and preserve upstream notices when redistributing.
