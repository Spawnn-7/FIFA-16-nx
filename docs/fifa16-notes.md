# Fifa 16 nx v0.1 — Porting Notes

## Game & Inputs
- **Title**: FIFA 16 (USA) (En,Fr,Es) — Title ID `454109EE`, Media ID `34ABB71D`, Base Version `0.0.0.10`
- **Disc `default.xex` SHA-256**: `BE7A0ABFD8D35E15B77DCD02DEEAD437FE16631F17E75675464BB8901D18D72A`
- **Image Base**: `0x82000000` | **Entry Point**: `0x826A2608` | **Image Size**: `33,095,680` bytes | **Default Stack**: `327,680` bytes
- **Title Update 2** (`tu0000000a_00000000`, extracted to `C:\EveryThing\Switch\Fifa 16 nx\update`):
  - `default.xexp`, `CardsDLLzf.xex.dllp`, `dlc/dlc_FootballCompEng/dlc/FootballCompEng/FootballCompEngzf.xex.dllp`, `dlc/dlc_powdll/dlc/powdll/powdllzf.xex.dllp`
  - `patch.big` (38.4 MB), `patch_fonts.big` (838 KB), `2dheads_patch.big` (7.9 MB)
- **DLC** (extracted to `C:\EveryThing\Switch\Fifa 16 nx\dlc`):
  - `Assets 20160317015543A` (8 KB)
  - `Squads 20160324015655` (3.2 MB)
- **Extra Modules (`.xex.dll`)**:
  - `CardsDLLzf.xex.dll` (3.32 MB)
  - `dlc/dlc_FootballCompEng/dlc/FootballCompEng/FootballCompEngzf.xex.dll` (1.45 MB)
  - `dlc/dlc_powdll/dlc/powdll/powdllzf.xex.dll` (1.58 MB)
- **Archives**: `data0..7.big`, `datax.big`, `cards0.big`, `eng_us.big`, `fre_fr.big`, `spa_mx.big`

## Reference Repos (Read-Only)
- `C:\EveryThing\Switch\renut_nx_ultimate_base` — base repo copied (no history) into `fifa16-nx`
- `C:\EveryThing\Switch\brazuca-nx` — FIFA 14 World Cup Brazil Switch port (primary FIFA reference)
- `C:\EveryThing\Switch\renut-nx` — method & renderer docs

## Build Environment (Laptop)
- OS: Windows 11, 7.88 GB RAM (keep parallel builds low: `-j2`)
- Visual Studio 2022 BuildTools (`C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools`)
- LLVM (`C:\Program Files\LLVM\bin`: `clang`, `clang++`, `lld-link`, `llvm-ar`, `llvm-rc`)
- Python 3.12 (`C:\Users\MEGA store\AppData\Local\Programs\Python\Python312\python.exe`) with `py7zr 1.1.5`
- devkitPro (`C:\EveryThing\Switch\devkitPro`: `devkitA64`, `libnx`, `uam.exe`, `elf2nro.exe`, MSYS2 `git.exe`)
- Switch `prod.keys` verified valid (255 entries, highest `master_key_16`) at `C:\EveryThing\Switch\Fifa 16 nx\Keys-23.5.0\prod.keys`

## Progress Log
- **2026-12-28**: Cloned `renut_nx_ultimate_base`, `brazuca-nx`, `renut-nx` (shallow, read-only).
- **2026-12-28**: Extracted FIFA 16 ISO (222 files, 7.3 GB), TU2 (21 files, 48.4 MiB), and DLC STFS packages outside the repo. Verified `default.xex` SHA-256.
- **2026-12-28**: Created `fifa16-nx` git repo from base copy (initial commit `28bc005`). Local git identity: `Spawnn <281343719+Spawnn-7@users.noreply.github.com>`.
- **2026-12-28**: Cleared Katamari hot/indirect/PGO lists and adapted `tools/pc_env.bat` for this laptop.
- **2026-12-28**: Built `sdk/out/win-amd64/rexglue.exe` (792/792 targets, Clang 20.1.8 + MSVC 14.44 + lld-link).
- **2026-12-28**: Confirmed XDK version **2.0.21256** (LIBCMT `2.0.11886`, C1/C2 `16.0.11886`, LINK `10.0.11886`) — same late XDK family as `brazuca-nx`'s 2.0.21250.
- **2026-12-28**: Ran full TU2 codegen (`tools/codegen.ps1`) across all 4 modules (`default.xex`, `CardsDLLzf.xex.dll`, `powdllzf.xex.dll`, `FootballCompEngzf.xex.dll`). Registered 14 unresolved branch targets (10 in `default.xex`, 2 in `CardsDLLzf`, 1 in `powdllzf`, 1 in `FootballCompEngzf`). Result: `972 written, 0 unchanged, 0 deleted` in 96.8s, 0 `unhooked_d3d_check` warnings.
- **2026-12-28**: Added `fifa16_cache_drive.{h,cpp}` (from `brazuca-nx` `wc14_cache_drive`) wired into `RenutApp::OnPostSetup`, guarded Katamari's `kGameNoLargePagesVa` / `kHiZOwnerVa` in `resource.cpp` to `0`, and bumped `tools/build_pc.bat` to `-j 8`.
- **2026-12-28**: `cc_entry_census.py` PASS: 115,810 functions, 47,081 pointer-reached, `none` reading `v0` or `v32-v63` on entry. `built_ptr_scan.py` reported 20 built-ptr candidates (to revisit if any hit "unregistered function"). Cleared remaining Katamari hot lists (`localized.txt`, `localized_bulk.txt`, `prefetch_ab.txt`) and set `RENUT_KATAMARI_SDK_NATIVES=OFF`.
- **2026-12-28**: Completed full `tools/post_codegen.py` across all 426 generated files (`unhooked_d3d_check`: 115,573 functions, none needing a hook of its own; `codegen_batch8`: done; `codegen_flavor.txt` written). Starting PC test build (`RENUT=OFF`, `-j 8`).
- **2026-12-29**: Built and linked PC test build (`RENUT=OFF`, `renut.exe` + all 3 DLL modules: `renut_CardsDLLzf_xex.dll`, `renut_FootballCompEngzf_xex.dll`, `renut_powdllzf_xex.dll`). Added `RENUT_AUTO_POST_CODEGEN` option and enabled `BANJO_REGISTER_O0` on PC. Removed Katamari-only `katamari_wmv_ffmpeg.cpp` and added `fifa16_renut_off_stubs.cpp`.
- **2026-12-29**: First PC boot (`boot2`, emulated Vulkan GPU): TU2 `default.xexp` applied cleanly (`0.0.0.10 -> 0.0.2.10`), `cache:` drive mounted, 44 achievements loaded, self-check `44544/44544` passed. Game executed past `XeKeysGetKeyProperties` / `XeKeysGetConsoleID` and stopped at first unregistered function: `0x83CA46A8` (lr `0x826ADD88`).
- **2026-12-29**: Fixed `tools/pointer_fixpoint.py` to point to `app/assets_tu2`, ran to fixpoint: **379 pointer-reached gap functions** registered (including `0x83CA46A8`). Rebuilt `renut.exe` cleanly.
- **2026-12-29**: **`boot3` SUCCESS on PC!** FIFA 16 TU2 booted cleanly to the **1280x720 Messi title screen** with full audio (`1877 frames with data, 0 silence`), `powdllzf.xex.dll` patched and registered (3,258 functions), 0 crashes over 45s. Located `setjmp` (`0x8371BB10`, body `0x8371BB2C`) and `longjmp` (`0x8371BDE0`, body `0x8371BE1C`).
- **2026-12-29**: **All 315 FIFA 16 TU2 D3D9 hooks + XDK 2.0.21256 device layout mapped & linked (`RENUT=ON` PC build)**:
  - `kRenderStateTable = 0x83D48878` (101 records), `kSamplerStateTable = 0x83D48D38` (20 records) — all 222 state hooks exact.
  - All 93 non-state D3D hooks + 4 raw hooks (`BeginTiling = 0x8378BCD8`, `EndTiling = 0x8378C048`, `AddRef = 0x83791A58`, `Release = 0x837928A8`) mapped and verified.
  - Device globals mapped: `GuestGetCurrentThreadId = sub_8247AFD8`, `GameXMemFree = sub_82684AC0`, `kGlobalQwordVa = 0x83D48E30`, `kVdGlobalDeviceImportSlot = 0x82000874`, `kDeviceCapsVa = 0x821D64B0`, `kFullViewport = 0x821D636C`, `kFormatTable = 0x821B41F8`, `kGameNoLargePagesVa = 0x83E864C8`, `kHiZOwnerVa = 0x83E84EA8`.
  - Added XDK 2.0.21250+ `_unused_hook` wrappers for `D3DSurface_LockRect` and `D3DLineTexture_LockRect`.
  - `renut1` captured **441 FIFA 16 shaders** (155 VS, 286 PS); compiled cleanly through XenosRecomp + official DXC (`dxcompiler.dll` + `dxil.dll`) into `shader_cache.cpp` (`1.12 MB` DXIL zstd, `806 KB` SPIR-V zstd).
  - Found `banjo_late_input = false` needed (FIFA 16 reads controller on a non-swapping thread: `first reads on the swapping thread 0, on another 380`).
  - Added 17 pointer-reached gap functions to `dll_powdll.toml` (fixing runtime hit `0x897323D8`) and 65 to `dll_cards.toml` via `tools/dll_pointer_scan.py`.
  - Fixed 42s 3D loading hang by porting `brazuca-nx`'s `AnswerOcclusionBatch` hook to FIFA 16's `D3DOcclusionQueryBatch_Lock`/wait (`sub_83790018`, stride 64).
- **2026-12-29**: **`renut_match1` SUCCESS on PC Renut Vulkan renderer!** Reached **live 3D FIFA 16 match gameplay** (Controller Select -> Team Select -> 3D Kit Select with rendered kits -> Pre-Match Lineup -> Skill Game -> 3D Match Walkout Cutscene -> In-Match Pause Menu), 362,029 draws in 10s, **0 missing shaders**, **0 crashes**, **0 verify differences**, and **`delta layout guard: 32 clean looks (4096 marked groups, 113 changed, every change marked): retired`** (proving XDK 2.0.21256 `d3d.h` layout is exact). Note: pitch/stadium lighting is dark in-match (same `wc14_resolve_writeback` / resolve readback issue solved in `brazuca-nx` — queued to port).
- **2026-12-29**: **Switch deko3d shaders & static DLL modules ready**:
  - Built host `spirv-cross.exe` (MSVC) and ran `tools/switch_shaders.ps1` + `deko3d_shader_package.py` + `renut_switch_shader_cache.py`: **441/441 shaders compiled to DKSH (0 failed)** -> `app/out/renut_switch/deko3d_glsl.bin` (`901 KB`) + `shader_cache_switch.cpp` (`116 KB`).
  - Ported `brazuca-nx`'s Switch static DLL module linking (`fifa16_switch_modules.cmake`, `fifa16_localize.cmake`, `fifa16_static_modules.cpp`) for all 3 DLLs (`CardsDLLzf`, `powdllzf`, `FootballCompEngzf`), configured `setjmp`/`longjmp` (`0x8371BB10` / `0x8371BDE0`), and adapted `tools/build_switch.bat` for `C:/EveryThing/Switch/devkitPro` (`JOBS=2`, deko3d-only).
  - Running full `tools/post_codegen.py` prior to building the Switch deko3d NRO.
- **2026-12-30**: **`v0.1` Live Switch Hardware Verification (Console Runs 1 & 2)**:
  - Fixed `app/cmake/fifa16_localize.cmake` hex symbol size regex (`(0x[0-9a-fA-F]+|[0-9]+)`) so `CardsDLLzf`'s `0x4b620` `PPCFuncMappings` is localized and never shadows `default.xex`'s `0x1c7400`.
  - Booted and played live 11v11 Kick-Off on real Switch hardware (4-core 39-bit Sphaira forwarder) with **0 graphical glitches** and **0 missing shaders**.
  - Console run 2 profile (`out/console_runs/run2/rex_profile.log`, 9,770 A57 samples/10s): GPU at 460.8 MHz = **10.72 ms** mean (36% headroom for 60 fps), `renut render` = 1.86 ms; CPU is 100% the bottleneck (`XT#81A` EA Audio DSP 41.2% mean / 75.6% max, `XT#AEE` render submit 40.7%, `XT#71C` animation/physics 27.0%, `Main XThread` 25.7%, `renut render` 16.5% with 12.7% in `CompleteLevelReadbacksLocked`).
- **2026-12-30**: **`v0.2.0` Build Complete (`FIFA 16 NX` by `Spawnn-7`)**:
  - **Branding & Icon**: NACP set to Name=`FIFA 16 NX`, Author=`Spawnn-7`, Version=`0.2.0`, embedded 256×256 JPEG icon (`tools/switch/icon/fifa16_icon.jpg`, copied to package for Sphaira forwarder).
  - **Visual & Clock Fixes**: Disabled `banjo_gpu_boost` (prevents Horizon APM from fighting Orizon OC / dropping GPU to 76 MHz), `nier_resolve_level_readback = false`, `banjo_renut_point_minmax_radius = false`, `sasrt_gpu_target_wait_tracked = false` (fixes over-bright pitch & eliminates 119k deko3d 4 KiB block allocations), and hooked **SMAA** on the final tone-map composite PS right before HUD (`banjo_renut_smaa_after_ps = "E0110A5ECABF00BD"`, frame 6815 draw 322).
  - **Audio**: Confirmed `audio_speaker_config = 1` is ignored by FIFA 16 (still fills all 6 channels); set `banjo_xma_frame_cache_mb = 256` and `banjo_system_core_xma = true`.
  - **CPU Optimization (`181` verified hot functions)**:
    - Wired 3 base-library hand natives (`tools/natives_find.py --xdk 21256` found 30 exact matches): `sub_826929B0` (`memcpy`, #1 on Main XThread), `sub_82693700` (`memset`, #7 on Main XThread), and `sub_837A01C8` (D3D state flush).
    - Machine-optimized top **178** real Switch A57 hot functions from console run 2 (`tools/switch_hot_bulk.py --min-samples 10`, including #1 `sub_83A72280` 451 samples, `sub_825E2A50` 220 samples, `sub_83A51020` 213 samples), with `SASRT_HOT_IN_PLACE=ON` on Switch.
    - PC 3D gameplay guard verification (`renut_v02_verify2`, 150s): **238,979** compared calls + **142,380** prefix-verified calls, **0 differences** (`memcpy`: 67,714 compared / 0 diff; `memset`: 9,715 compared / 0 diff; `r1` mirror: 676.9M / 0 diff; stack/call forwards: 11.4M / 0 diff). Dropped 5 bulk copies that failed the guard (`830BF4E8`, `830C1248`, `8259F428`, `82735E50`, `82740C90`).
  - **Offline DKSH Shader Cache**: Built `deko3d_shaders.bin` (`8.41 MB`, **1,182 variants**, 0 failed) from console run 2's `pipeline_list.bin` (`--raw-inputs`, `--generic`, `--shipped-only`, merged).
  - **Switch `v0.2.0` NRO Verified**: `fifa16-nx.nro` (`121.8 MB`), ELF `renut.elf` (`149.18 MB`), `fixed_ctx_check.py`: **`140,485` functions; `0` change `x27`, `0` host functions call the game without `RexGuestCall`**, `GLOBAL PPCFuncMappings` = `0x1c7400` only. Packaged in `C:\EveryThing\Switch\Fifa 16 nx\out\switch_package\fifa16-nx\`.
