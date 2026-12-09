# Hailmary combined candidate — build and test

This guide applies to `feat/hailmary-sousa-full3-larpcity13`. It builds the source and installs it into a **separate copy** of an existing working runtime. It does not create a ready-to-run full package by itself.

## Before you start

Required:

- Windows 10/11 x64.
- Rust toolchain compatible with this checkout's `rust-toolchain.toml`.
- Visual Studio 2022 C++ Build Tools (MSVC).
- Windows SDK with DirectX Shader Compiler (`dxc.exe`).
- A working copy of the game and a known-good Hailmary/Sousa runtime for the test folder.

Do not overwrite your only working runtime. Keep the original folder as your rollback copy.

## 1. Download the source

Download the [candidate branch ZIP](https://github.com/BIGHUBBER/Hailmary/archive/refs/heads/feat/hailmary-sousa-full3-larpcity13.zip) and extract it to a short path, for example:

```text
C:\Dev\Hailmary-Combined
```

Open PowerShell in that extracted folder. Confirm the terminal is at the folder containing `Cargo.toml`.

## 2. Confirm DXC is available

The build script compiles Hailmary's replacement HLSL shaders. DXC is resolved from the `DXC` environment variable, the Windows Kits SDK installation, or `PATH`.

Check:

```powershell
where.exe dxc
```

If DXC is installed but not found, set `DXC` to the full path of `dxc.exe` for that PowerShell session, then build again.

## 3. Build and run checks

Run these commands from the source root:

```powershell
cargo test --workspace
cargo check --workspace --features diagnostics
cargo build --release -p larp
```

The release executable should be produced at:

```text
target\release\larp.exe
```

The build script should also produce the replacement-shader directory:

```text
target\shader-replace\
```

Do not treat a partially completed build as successful. Check the command's exit code and confirm both outputs exist.

## 4. Create a separate runtime copy

1. Copy your complete working runtime folder.
2. Name the copy something obvious, such as `Hailmary-Combined-Test`.
3. Leave the original runtime untouched.
4. In the **test copy only**, replace `bin\larp.exe` with the new `target\release\larp.exe`.
5. In the **test copy only**, rename the old `bin\shader-replace` folder to `shader-replace-old` or remove it.
6. Copy the complete generated `target\shader-replace` folder into `bin\shader-replace`. Keep its generated subfolders and files; do not merge it into the old folder.

Keep the rest of the runtime package unchanged: launch scripts, configuration, game path, data, saves, mods and other runtime DLLs.

## 5. Preserve the shader cache

This candidate has a **FULL shader-translator cache change**. On first launch, the runtime detects the new translator identity and refreshes the LARP-owned shader translation buckets automatically.

- Keep the existing cache folder.
- Do not manually delete the cache or try to precompile the game's shaders.
- The first run may take longer and may stutter while missing game shaders and pipelines are created.
- Later runs should reuse the newly populated cache.
- Pipeline blobs with an incompatible identity are not reused; the old blobs are retained by default.

The generated `target\shader-replace` folder is build output for replacement HLSL. It is not the runtime shader-translation cache.

If your launcher sets `LARP_CACHE_DIR` to a location shared with another install, configure the test copy to use its own cache path. Do not let the candidate prune or refresh a cache shared with your known-good install.

## 6. Launch the test copy

Launch the duplicate runtime using its normal `series-s.cmd` script and keep your existing Series S settings for the first pass. Do not change several settings at once.

The small-copy packer is automatic on native Windows AMD when the effective DXGI local-memory budget is below 10 GiB. Leave it at its default behaviour for the first test.

To isolate the packer's effect later, repeat the same route and settings with this environment variable set for the candidate launch:

```text
LARP_PACK_COPIES=0
```

That disables the new packing path while keeping the rest of the candidate unchanged. `LARP_PACK_COPIES=1` forces the path for diagnostics, but the normal auto mode is the recommended first run.

## 7. Use a matched comparison

Compare against the known-good Sousa FULL-2 runtime with the same:

- Series S profile, resolution and in-game graphics settings.
- Upscaler, quality mode, sharpening and frame-generation configuration.
- Game save, route, weather/time where practical, and test duration.
- Background applications and driver version.

Record lighter/outside-city and dense-city results separately. Capture both native/rendered FPS and displayed FPS with frame generation; do not compare generated FPS alone.

### Test record

| Field | Record |
|---|---|
| Candidate commit | |
| GPU / driver | RX 6600 XT 8 GB / |
| CPU / system RAM | |
| Profile / resolution | |
| Upscaler / quality / sharpening | |
| Frame generation | |
| Scene / route / duration | |
| Native or rendered FPS | |
| Displayed FPS with FG | |
| Frame-time spikes / stutter | |
| DXGI local-memory use | |
| Texture clarity / pop-in / ghosting | |
| Crashes / log errors | |
| `LARP_PACK_COPIES` | Default / 0 / 1 |

## 8. Roll back

Close the game and launch from your untouched original runtime folder. The candidate is installed only in the duplicate folder; no driver, BIOS, firmware, voltage, clock or power-limit changes are required.

## What has not been verified yet

Source review is not a substitute for execution. For this candidate, the following still need to be confirmed:

- Windows CI and workspace checks.
- Successful local Windows release build and DXC shader output.
- Successful launch on the RX 6600 XT.
- Matched gameplay comparison against Sousa FULL-2.
- Same-candidate A/B test with `LARP_PACK_COPIES=0`.

Do not report the candidate as stable or faster until these checks are complete.
