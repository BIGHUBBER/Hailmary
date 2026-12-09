# Hailmary combined candidate — complete build and installation guide

This guide is for anyone who wants to compile and run the current Hailmary candidate on Windows. It separates **getting the source**, **compiling it**, and **assembling a complete runtime folder**. Those are three different things.

> **Current status:** Hailmary is currently distributed as source code only. There is no verified, ready-to-run Hailmary binary package yet. You must compile the source yourself, or use outputs you already compiled from the same source revision.

## First: choose the path that matches your situation

| Your situation | What to do |
|---|---|
| **I am new. I have never installed LARP.** | Follow **Path A**. Download the Hailmary source, compile it, and use the upstream FULL runtime package as the folder that supplies launch scripts and supporting files. |
| **I already have a complete Sousa FULL-3 LARP folder.** | Follow **Path B**. Copy the whole folder, then install the newly compiled Hailmary outputs into the copy. |
| **I already compiled this exact Hailmary source revision.** | Skip the compiler section and go to **Install the compiled outputs**. You need both larp.exe and the complete target\shader-replace folder from that same build. |
| **I only have a larp.exe file.** | That is not a complete installation. You still need a FULL runtime folder and the matching replacement-shader folder. An EXE by itself is not enough to launch the game. |

**Important:** Do not use the Hailmary source ZIP as though it were a ready-to-run LARP package. It contains the code to compile, but not the complete Larp runtime distribution.

## What you download — and what each download is for

You need two separate downloads for a clean first-time setup:

### 1. Hailmary source code — this is what you compile

[Download the Hailmary candidate source ZIP](https://github.com/BIGHUBBER/Hailmary/archive/refs/heads/feat/hailmary-sousa-full3-larpcity13.zip)

It contains the Rust source, Cargo workspace, replacement-shader source files and build instructions. Compiling it produces:

- target\release\larp.exe
- target\shader-replace\ — the compiled replacement shaders and their required subfolders/sidecar files.

### 2. A complete LARP runtime package — this supplies the files the source ZIP does not contain

[Download SousaTrashBin v1.2.4-amd-full-3 — Windows FULL package](https://github.com/SousaTrashBin/larp/releases/download/v1.2.4-amd-full-3/larp-v1.2.4-amd-full-3-windows-FULL.zip)

Use the **FULL** package, not the smaller UPDATE package. This supplies the runtime folder structure and supporting files, including launch scripts and packaged runtime components. We use it as a clean runtime base, then replace its prebuilt larp.exe and replacement shaders with the ones you compile from Hailmary.

The upstream release publishes this FULL ZIP with SHA-256:

```text
6efbd44bccc86a3afabcfe732b99c24dcd3a9b47a736e463b9f3e9c14454f1c5
```

After downloading, you can verify it in PowerShell:

```powershell
Get-FileHash .\larp-v1.2.4-amd-full-3-windows-FULL.zip -Algorithm SHA256
```

The result should match the hash above.

**Do not use an UPDATE ZIP as your clean runtime base.** An UPDATE archive is intended to update an existing complete runtime and does not replace the FULL package for a first install.

The runtime package does not include the game. You must already have your own unpacked game files.

---

# Path A — first-time setup (start from zero)

This is the recommended route for someone who has never installed LARP and wants to build Hailmary from a fresh source download.

## A1. Install the build tools

You need a Windows 10/11 64-bit PC and:

1. **Rust 1.98.1** — install through [rustup.rs](https://rustup.rs/). This repository pins the toolchain in rust-toolchain.toml; Rustup will select/download it when Cargo is run from the source folder.
2. **Visual Studio 2022 Build Tools** — install the **Desktop development with C++** workload, including the MSVC x64/x86 build tools and a Windows 10/11 SDK. [Visual Studio downloads](https://visualstudio.microsoft.com/downloads/).
3. **DirectX Shader Compiler (DXC)** — the build compiles Hailmary's HLSL replacement shaders. The build script checks the Windows Kits SDK location and then PATH; you can also point it to DXC using the DXC environment variable.
4. An internet connection for Cargo to download Rust crates on the first build.

You do **not** need Git to follow this guide; the source ZIP is sufficient.

## A2. Download and extract the Hailmary source

1. Download the [candidate source ZIP](https://github.com/BIGHUBBER/Hailmary/archive/refs/heads/feat/hailmary-sousa-full3-larpcity13.zip).
2. Extract it to a short, simple path, for example:

```text
C:\Hailmary\Source
```

3. Open PowerShell in that extracted folder.
4. Confirm that the current folder contains Cargo.toml, Cargo.lock, apps\, crates\ and shaders\.

Do not run Cargo from inside apps\larp\. Run the commands from the top-level folder containing the workspace Cargo.toml.

## A3. Check Rust and DXC

Run:

```powershell
rustc --version
cargo --version
where.exe dxc.exe
```

The Rust compiler should report **1.98.1** when run inside this checkout.

If where.exe dxc.exe cannot find DXC, the build script may still find it under Windows Kits. You can locate it with:

```powershell
Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\bin\*\x64\dxc.exe' -ErrorAction SilentlyContinue
```

If you find it, set the path for the current PowerShell window (replace the example with the actual path shown on your PC):

```powershell
$env:DXC = 'C:\Program Files (x86)\Windows Kits\10\bin\<SDK_VERSION>\x64\dxc.exe'
& $env:DXC -version
```

Keep that PowerShell window open while building so the DXC variable remains set.

## A4. Compile and run the checks

From the **top-level Hailmary source folder**, run each command in order:

```powershell
cargo test --workspace
if ($LASTEXITCODE -ne 0) { throw "Workspace tests failed." }

cargo check --workspace --features diagnostics
if ($LASTEXITCODE -ne 0) { throw "Diagnostics check failed." }

cargo build --release -p larp
if ($LASTEXITCODE -ne 0) { throw "Release build failed." }
```

The first build downloads dependencies and compiles the Rust project. The LARP build script also uses DXC to compile the replacement HLSL files. A successful executable build is not complete unless the replacement-shader build also finishes successfully.

When the release build completes, confirm both outputs exist:

```powershell
Test-Path .\target\release\larp.exe
Test-Path .\target\shader-replace
(Get-ChildItem .\target\shader-replace -Recurse -File).Count
```

The first two commands should return True. The file count should be greater than zero. The folder must contain the generated shader files and generated subfolders; do not copy only the top-level files.

**Your compiled outputs are now ready.** They are not yet a complete LARP installation. Continue to A5.

## A5. Download and prepare the FULL runtime folder

1. Download the [Sousa FULL-3 Windows FULL ZIP](https://github.com/SousaTrashBin/larp/releases/download/v1.2.4-amd-full-3/larp-v1.2.4-amd-full-3-windows-FULL.zip).
2. Verify its SHA-256 using the hash in the download section above.
3. Extract it to a folder such as:

```text
C:\Hailmary\Runtime-Base
```

4. Find the folder directly containing configure.cmd, series-s.cmd, series-x.cmd and bin\. This is the **runtime root**. The folder may be named Larp; the exact name is not important.
5. Make a complete copy of that runtime root and name the copy:

```text
C:\Hailmary\Hailmary-Test
```

Keep the unmodified Runtime-Base folder. It is your clean fallback.

Before continuing, the Hailmary-Test folder should contain at least:

```text
Hailmary-Test\
├── configure.cmd
├── series-s.cmd
├── series-x.cmd
└── bin\
    ├── larp.exe
    ├── D3D12\
    ├── fsr\
    └── shader-replace\
```

The FULL package contains additional files and optional components; keep them. Do not trim the runtime down to just the folders shown above.

## A6. Install your newly compiled Hailmary outputs

Open a new PowerShell window or use the one where you built Hailmary. Set these two paths to match your PC:

```powershell
$SourceRoot = 'C:\Hailmary\Source'
$RuntimeRoot = 'C:\Hailmary\Hailmary-Test'
$Bin = Join-Path $RuntimeRoot 'bin'
```

Check that the paths are correct:

```powershell
if (!(Test-Path (Join-Path $SourceRoot 'target\release\larp.exe'))) { throw "Compiled larp.exe not found." }
if (!(Test-Path (Join-Path $SourceRoot 'target\shader-replace'))) { throw "Compiled shader-replace folder not found." }
if (!(Test-Path (Join-Path $Bin 'larp.exe'))) { throw "Runtime bin\larp.exe not found. Check RuntimeRoot." }
if (!(Test-Path (Join-Path $RuntimeRoot 'series-s.cmd'))) { throw "series-s.cmd not found. RuntimeRoot must be the folder containing the launch scripts." }
```

Now replace the executable and the **entire** replacement-shader folder:

```powershell
# Keep a copy of the runtime's original executable for rollback.
Copy-Item (Join-Path $Bin 'larp.exe') (Join-Path $Bin 'larp.exe.upstream-backup') -Force

# Move the old shader folder out of the way. Do not merge old and new shader files.
$OldShaders = Join-Path $Bin 'shader-replace'
$ShaderBackup = Join-Path $Bin 'shader-replace.upstream-backup'
if (Test-Path $ShaderBackup) { Remove-Item $ShaderBackup -Recurse -Force }
if (Test-Path $OldShaders) { Move-Item $OldShaders $ShaderBackup }

# Install the complete shader output generated by this Hailmary source checkout.
Copy-Item (Join-Path $SourceRoot 'target\shader-replace') $OldShaders -Recurse

# Install the Hailmary executable built from this same checkout.
Copy-Item (Join-Path $SourceRoot 'target\release\larp.exe') (Join-Path $Bin 'larp.exe') -Force
```

This replaces only the executable and replacement shaders. Keep the rest of the FULL runtime package unchanged: launch scripts, D3D12\, fsr\, dlss\ or other optional support folders, configuration files, data, saves and mods.

## A7. Point the runtime at your game and launch

1. If this is your first LARP install, run configure.cmd from the Hailmary-Test folder and select your unpacked game directory — the folder containing game_scarlett_master.exe.
2. For an RX 6600 XT with 8 GB VRAM, use **series-s.cmd** for the first test. Do not launch larp.exe directly; the launcher sets required runtime paths and environment variables.
3. Leave your existing Series S settings unchanged for the first run.
4. Allow the first launch to complete its shader/pipeline work. It may take longer or hitch while the new translator and pipelines populate their caches.

### First-run cache behaviour

This Hailmary candidate has a **FULL shader-translator cache change**:

- Keep the cache\ folder. Do not manually delete it.
- The runtime detects the new translator identity and refreshes the relevant LARP-owned shader translation buckets automatically.
- Missing game shaders and D3D12 pipelines are created lazily at runtime. There is no need to precompile the game's shaders manually.
- The replacement HLSL output in bin\shader-replace\ is separate from the runtime shader cache.
- If you customized LARP_CACHE_DIR so that two installations share an external cache, give the Hailmary test copy its own cache directory. Do not allow the test copy to refresh a cache shared with your known-good install.

## Path B — you already have a complete Sousa FULL-3 runtime

You do not need to download the FULL runtime ZIP again.

1. Close the game.
2. Copy the **entire** working FULL-3 runtime folder to a new test folder.
3. Keep your original installation untouched.
4. Follow **A6** to install the Hailmary larp.exe and complete shader-replace\ output in the copy.
5. Follow **A7** to launch the duplicate.

A runtime folder means the folder with configure.cmd, series-s.cmd and bin\. A standalone larp.exe, an UPDATE ZIP, or the source-code ZIP is not a complete runtime folder.

For this candidate, use the FULL-3 package as the recommended runtime base because the source integration is based on Sousa FULL-3. Keep your known-good Sousa FULL-2 folder separately for performance comparison/rollback; do not overwrite it.

## Path C — you already have the compiled Hailmary outputs

You can skip A1–A4 only when you have **both** of these from the same Hailmary source checkout:

- target\release\larp.exe
- the complete target\shader-replace\ directory.

If you received only the EXE, or you do not know which source revision produced the files, compile the current source again using A1–A4. Then install the outputs using A6.

There is currently no official, verified Hailmary EXE download. Do not assume an EXE from another LARP fork or an older Hailmary build matches this candidate.

## Optional: isolate the new copy-packing optimisation

The copy-packing path automatically enables on native Windows AMD adapters when the effective DXGI local-memory budget is below 10 GiB.

- Normal first test: leave the environment variable unset and use automatic detection.
- A/B test without the new packer: set LARP_PACK_COPIES=0 for the candidate launch.
- Force the packer for diagnostics: set LARP_PACK_COPIES=1.

Only use the A/B switch after you have a successful normal launch. Keep the same route, settings and test duration for both runs.

## Compare it fairly with your known-good build

Use the known-good Sousa FULL-2 runtime as the baseline and the Hailmary copy as the candidate. Keep the test conditions matched:

- Same Series S profile, resolution and graphics settings.
- Same upscaler, quality level, sharpening and frame-generation mode.
- Same save, route and approximate weather/time.
- Same GPU driver and background applications.
- Record lighter/outside-city and dense-city scenes separately.

Record **native/rendered FPS and generated/displayed FPS separately**. Also note frame-time spikes, stutter, texture pop-in/blur, ghosting, memory use and crashes. Do not judge the result from generated FPS alone.

## Roll back

Close the game. The simplest rollback is to launch your untouched original runtime folder.

If you need to restore the unmodified FULL-3 runtime inside the test folder, restore the backups created in A6:

```powershell
$Bin = 'C:\Hailmary\Hailmary-Test\bin'
Copy-Item (Join-Path $Bin 'larp.exe.upstream-backup') (Join-Path $Bin 'larp.exe') -Force
if (Test-Path (Join-Path $Bin 'shader-replace')) { Remove-Item (Join-Path $Bin 'shader-replace') -Recurse -Force }
Move-Item (Join-Path $Bin 'shader-replace.upstream-backup') (Join-Path $Bin 'shader-replace')
```

Do not change GPU clocks, voltage, power limits, BIOS, firmware or drivers for this test.

## Troubleshooting the build

| Symptom | What to check |
|---|---|
| cargo is not recognised | Install Rust with rustup, then reopen PowerShell. |
| Rust version is not 1.98.1 | Run Cargo from inside the extracted Hailmary source folder so rust-toolchain.toml selects the pinned toolchain. |
| MSVC linker or link.exe missing | Install/repair Visual Studio 2022 Build Tools with **Desktop development with C++** and the Windows SDK. |
| Build says DXC did not start | Locate dxc.exe under Windows Kits or install the SDK component that supplies it; set $env:DXC to its full path. |
| A shader fails to compile | Keep the full Cargo error text, especially the shader filename and DXC diagnostic. Do not delete source shader files. |
| target\release\larp.exe exists but shader folder is missing/empty | The build did not complete successfully. Re-run cargo build --release -p larp and resolve the build-script/DXC error. |
| Runtime reports no replacement shaders | Confirm the complete generated folder is at <runtime>\bin\shader-replace\ beside larp.exe; do not leave it only under the source target\ folder. |
| Game fails before launch | Confirm you installed into a complete FULL runtime folder, kept its supporting bin\ components, ran configure.cmd, and launch with series-s.cmd. |

When asking for help, include the exact command that failed and the complete error output. Do not post game files or copyrighted assets.

## What is and is not verified

This guide describes the intended build/install process based on the repository and its upstream FULL runtime package. It does **not** mean the current Hailmary candidate has already passed CI or gameplay validation.

The following still need confirmation for the exact candidate:

- Windows workspace tests and diagnostics check.
- Successful Windows release build and DXC shader output.
- Successful launch from the assembled runtime.
- RX 6600 XT gameplay comparison against Sousa FULL-2.
- Same-candidate A/B comparison with LARP_PACK_COPIES=0.

Until those checks are complete, treat Hailmary as an experimental source candidate, not a stable public release.
