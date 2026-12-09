# Hailmary combined RX 6600 XT candidate

Base: Hailmary `feat/rx6600xt-optimization` at `4bf3c5f2f32fb2431b79b91e0a3d182497489f02`.

This candidate layers SousaTrashBin's `v1.2.4-amd-full-3` source delta onto Hailmary, preserving Hailmary's 8 GiB empty-texture-heap policy, geometry map-only copy-queue wait, and read-only GPU memory capture tool. It then adds LarpCity v1.3.0 AMD's focused small-copy packing path.

## Imported from Sousa FULL-3

The 47-commit, 59-file source delta was based on the exact same `v1.2.4-amd-full` base as Hailmary. It includes command-list submission and descriptor-table performance work, SSR and thick-volume mip fixes, readback/cache and allocator correctness fixes, draw-scratch overflow protection, enhanced-barrier and descriptor-table crash fixes, shader workaround support and loader/config hardening.

Hailmary-specific `Host::tiles_behind_copies` and the map-only geometry queue ordering in `sparse.rs` are retained; the helper is re-added to the FULL-3 host implementation.

## Imported from LarpCity v1.3.0 AMD

- Adds `copyheaps.rs`: copies up to 192 KiB are packed at 64 KiB offsets into fresh 256 KiB buffer-only heaps (four 64 KiB copies per heap).
- Each placed resource keeps its heap alive through COM private data until the resource is destroyed. Slots are not reused. The allocator does not request `D3D12_HEAP_FLAG_CREATE_NOT_ZEROED`, so it relies on normal default heap initialization. Microsoft describes default heaps as **almost always** zeroed, not as an unconditional guarantee; this remains a correctness assumption that needs validation on the target driver/hardware. See [Microsoft's D3D12 heap flags documentation](https://learn.microsoft.com/en-us/windows/win32/api/d3d12/ne-d3d12-d3d12_heap_flags).
- Automatically enables only for native Windows AMD with effective DXGI local-memory budget under 10 GiB. `LARP_PACK_COPIES=0` disables and `=1` forces it for controlled A/B tests.
- Owned copies retain Hailmary's existing alias-pool and bounded 16 MiB owned-slab paths first; small-copy packing is the fallback before a committed resource.
- Uploaded copies use small-copy packing first unless the lookup requires a committed/zeroed resource; Hailmary's optional `LARP_COPY_SLAB` allocator remains the fallback.
- Allocation/placement failures fall back to the prior committed allocation behavior.

## Deliberately not imported from the entire LarpCity v1.3.0 AMD branch

LarpCity's AMD v1.3.0 line contains 129 commits over its v1.2.4 AMD tag and diverges from the general v1.3.0 tag. This candidate does not wholesale merge the large shader-translator/cache migration, frame-generation/host-device rewrites, input/mouse changes, and unrelated platform work. The scoped shader cache is valuable for future updates but is not necessary to validate the measured small-copy memory optimisation, and would add a one-time full shader translation/pipeline rebuild for v1.2.x users.

Hailmary's spare texture-heap retention policy is kept. It manages empty texture heaps, not small shadow/host-copy allocations, so it is complementary to the new copy packer rather than an alternative implementation.

## Shader and pipeline cache behaviour

This candidate is a **FULL shader-translator cache change** because Sousa FULL-3 changes `crates/larp-shader/src/emit/lower.rs`, `emit/mod.rs` and `lib.rs`. Those files are included in `larp_shader::sources()`, and `shader_cache::build()` hashes those sources into every shader translation key.

On the first run, after the host device is probed, the existing `translator.stamp` is compared with the new translator digest. A mismatch causes the runtime cache cleaner to preflight its paths and prune old LARP-owned shader cache buckets. Do not manually delete `cache\\`; keep it. The pipeline cache's identity also includes the executable/translator, so old incompatible pipeline blobs are not reused. They are not automatically removed by default, so preserving the cache is safe and avoids unnecessary data loss.

The runtime translates missing game shader containers on first use and creates missing D3D12 pipelines; an empty translation cache is supported. Separately, `apps/larp/build.rs` compiles the project's own replacement HLSL shaders using DXC into `target\\shader-replace\\` when outputs are absent or older than their sources/includes. DXC is taken from `DXC`, the newest Windows SDK under Windows Kits, or `PATH`. For the packaged runtime, copy the complete generated `target\\shader-replace\\` folder into `bin\\shader-replace\\` beside `larp.exe`, so the executable uses the replacements built from this source checkout. If that runtime folder is missing or unreadable, startup refuses the replacement-shader setup rather than running with an incomplete replacement set.

## Expected impact and caveats

The upstream LarpCity PR measured the change on an RX 6600 XT 8GB and reported roughly 400–450 MB less card memory in use plus improved p10 FPS and p99 frame times in a controlled 10-minute test. These are upstream author's results, not a promise for Hailmary. The optimization primarily reduces AMD committed-buffer allocation waste; it does not increase shader throughput directly.

Because Hailmary already has a 16 MiB owned-copy slab and a 64 MiB uploaded-copy slab, the actual marginal gain may differ from LarpCity's baseline. The new 256 KiB path is deliberately retained as a fallback and does not remove those existing allocators.

## Test plan

1. Keep Sousa FULL-2 untouched as the known-good fallback.
2. Build with `cargo build --release -p larp`; replace only `bin\\larp.exe` in a duplicate runtime folder.
3. Use the same Series S profile, resolution, FSR quality, FSR frame generation and route as the Sousa FULL-2 baseline.
4. Capture outside-city and dense-city scenes; record native FPS, generated FPS, frame-time spikes, DXGI local-memory use, texture pop-in/blur and stutters.
5. For a focused A/B of the new packer, compare the default auto setting with `LARP_PACK_COPIES=0` on the same candidate build and route.

## Validation status

This is a source candidate only. The GitHub Actions Windows build/tests must pass, then it must be compiled and gameplay-tested on the RX 6600 XT. No in-game result is claimed until those checks happen.
