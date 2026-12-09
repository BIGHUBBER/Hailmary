# Changelog

This file records Hailmary-specific changes and test status. It does not imply that a source candidate is a packaged release.

## Unreleased — combined RX 6600 XT candidate

**Candidate:** `feat/hailmary-sousa-full3-larpcity13`  
**Core source integration commit:** `f417aad9`  
**Review:** [Draft PR #2](https://github.com/BIGHUBBER/Hailmary/pull/2)  
**Status:** Experimental source candidate; build and target-hardware validation pending.

### Added

- SousaTrashBin LARP AMD `v1.2.4-amd-full-3` source delta layered over Hailmary's FULL-2-based RX 6600 XT branch.
- Selective LarpCity v1.3.0 AMD small-copy heap packing implementation.
- 256 KiB buffer-only heaps for eligible copies up to 192 KiB, with 64 KiB placement alignment.
- Native-Windows AMD auto gate for effective DXGI local-memory budgets below 10 GiB.
- `LARP_PACK_COPIES=0/1` switch for controlled A/B testing.

### Preserved

- Hailmary's 8 GB-aware spare-texture-heap retention policy.
- Geometry map-only copy-queue ordering change.
- Read-only GPU memory capture tool.
- Existing owned-copy alias pool and bounded slab paths.

### Cache and packaging impact

- **Shader cache: FULL translator change.** First launch refreshes LARP-owned shader translation buckets after detecting the new translator identity. Keep the existing cache; do not manually delete it.
- The Cargo build script compiles replacement HLSL with DXC into `target\\shader-replace\\`. Copy that complete directory into the test runtime's `bin\\shader-replace\\`.
- No ready-to-run binary package has been published for this candidate.

### Correctness caveat

- The packer relies on default D3D12 heap initialization. Microsoft describes default heaps as almost always zeroed, not as an unconditional guarantee; validate this assumption on the target driver/hardware before treating the feature as proven.

### Validation

- Source integration and review: completed.
- Windows CI/workspace checks: not verified for this revision.
- Windows release build and DXC output: pending.
- RX 6600 XT gameplay: pending.
- Matched comparison against Sousa FULL-2: pending.
- `LARP_PACK_COPIES=0` A/B comparison: pending.

No Hailmary performance gain is claimed until the target-hardware tests are completed. Any measurements published by the upstream LarpCity PR are upstream results, not Hailmary results.
