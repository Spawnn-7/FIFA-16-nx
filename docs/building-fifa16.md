# Building FIFA 16 NX from Source (PC & Nintendo Switch)

This guide covers building **FIFA 16 NX** (`v0.2.0`) from scratch using your own legally obtained Xbox 360 copy of **FIFA 16 (USA)** and **Title Update 2**, plus technical notes on `CardsDLLzf` (FUT) and networking integration.

> **No copyrighted game files, `default.xex`-derived generated code, or game shaders are stored in this repository.** Every generated file under `app/generated*` and `app/shader_cache*.cpp` is created locally from your own copy of the game.

---

## 1. Stack & Versions

| Component | Version / Baseline |
|---|---|
| **Base** | `renut_nx_ultimate_base` (`4ed568fb`, Ports 988–2099) |
| **ReXGlue SDK** | Bundled in `sdk/` (C++23, built from source) |
| **Renderer** | Renut (`app/src/renut_engine/gpu/`) on Plume (`app/thirdparty/plume/`) + `uam` (`app/thirdparty/uam/`) — **deko3d only** on Switch (no NVK/Vulkan linked) |
| **Switch Toolchain** | devkitPro `devkitA64` (GCC 16.1.0), `libnx` 4.12.0, `deko3d` |
| **PC Toolchain** | Windows 10/11, LLVM/Clang 20+, Visual Studio 2022 Build Tools (CMake + Ninja), Vulkan SDK 1.4+, Python 3.12 |
| **Target Title** | FIFA 16 (USA: En, Fr, Es) — Title ID `454109EE`, Media ID `34ABB71D`, TU2 `0.0.2.10` (`default.xex` SHA-256 `be7a0abfd8d35e15b77dcd02deead437fe16631f17e75675464bb8901d18d72a`) |

---

## 2. Preparing Your Own Game Files (Outside the Repo)

1. Extract your **FIFA 16 (USA)** Xbox 360 `.iso` into a local folder (e.g., `../game/`).
2. Extract **Title Update 2** (`tu0000000a_00000000`) using `python tools/stfs_extract.py` into `../update/` (contains `default.xexp`, `CardsDLLzf.xex.dllp`, `dlc/dlc_powdll/.../powdllzf.xex.dllp`, `dlc/dlc_FootballCompEng/.../FootballCompEngzf.xex.dllp`, etc.).
3. Point `app/renut_manifest.toml` and `app/config/dll_*.toml` to your local `default.xex` / DLL paths (or place/link them in `app/assets_tu2/`).

---

## 3. Code Generation (Main Executable + 3 DLL Modules)

FIFA 16 loads **four** PowerPC modules:
- `default.xex` → `app/renut_manifest.toml` + `app/overrides.toml` → `app/generated/`
- `CardsDLLzf.xex.dll` *(FUT / Ultimate Team module)* → `app/config/dll_cards.toml` → `app/generated_cards/`
- `powdllzf.xex.dll` → `app/config/dll_powdll.toml` → `app/generated_powdll/`
- `FootballCompEngzf.xex.dll` → `app/config/dll_footballcompeng.toml` → `app/generated_footballcompeng/`

### Generate & Post-Process
```powershell
# 1. Build rexglue.exe (host) and run codegen for all 4 modules
powershell -File tools/codegen.ps1

# 2. Run post-codegen passes on app/generated/
#    (On 8 GB RAM machines, set FIFA16_LOW_RAM=1 to skip the 4 multi-GB whole-program passes)
$env:FIFA16_LOW_RAM = "1"
$env:DMC_MODULE_CARDS = "0"
python tools/post_codegen.py

# 3. Apply fixed_ctx (x27) to the 3 DLL modules so fixed_ctx_check passes with 0/0
python tools/fixed_ctx.py --gen app/generated_cards
python tools/fixed_ctx.py --gen app/generated_powdll
python tools/fixed_ctx.py --gen app/generated_footballcompeng
```

---

## 4. `CardsDLLzf` & Multi-Module Static Linking on Switch

Horizon OS (Switch) does not dynamically load Xbox 360 DLLs, so all three DLL modules (`CardsDLLzf`, `powdllzf`, `FootballCompEngzf`) are **statically linked** into the Switch NRO:

- **`app/cmake/fifa16_switch_modules.cmake`**: Compiles the 3 DLL targets as static archives (`librenut_CardsDLLzf_xex.a`, `librenut_powdllzf_xex.a`, `librenut_FootballCompEngzf_xex.a`), merges each into a single relocatable object, and links them into `renut`.
- **`app/cmake/fifa16_localize.cmake`**: Localizes every hidden symbol (including each DLL's `PPCFuncMappings` table, matching both decimal and `0x`-hex sizes) via `objcopy` so `CardsDLLzf`'s table never shadows `default.xex`'s `0x1c7400` `GLOBAL PPCFuncMappings`.
- **Runtime Registration**: Registered at startup so `LoadUserModule("game:\\CardsDLLzf.xex.dll")` resolves directly to the statically linked PowerPC dispatch table.

---

## 5. Shaders & Building the Switch NRO

1. **Capture & translate shaders on PC** (first PC build with `tools/build_pc.bat`):
   - Run the PC build to capture shaders, then compile the Switch deko3d GLSL package:
     ```powershell
     powershell -File tools/switch_shaders.ps1
     ```
   - This produces `app/out/renut_switch/deko3d_glsl.bin` and `shader_cache_switch.cpp`.
   - Optionally pre-compile the offline DKSH cache from a console `pipeline_list.bin`:
     ```powershell
     python tools/deko3d_variant_cache.py --list pipeline_list.bin --raw-inputs pipeline_list.bin --glsl out/deko3d_shaders/glsl --generic --shipped-only --out deko3d_shaders.bin --jobs 4
     ```
2. **Build the Switch NRO** (adjust `DEVKITPRO` / `JOBS` in `tools/build_switch.bat` if needed):
   ```cmd
   set JOBS=2
   tools\build_switch.bat
   ```
   Output: `app/out/switch/renut.nro` (and unstripped ELF `app/out/switch/renut`).
3. **Mandatory post-build audit**:
   ```powershell
   # Must report: 0 change x27, 0 host functions call the game without RexGuestCall
   python tools/fixed_ctx_check.py --objdump "$env:DEVKITPRO\devkitA64\bin\aarch64-none-elf-objdump.exe" app/out/switch/renut
   ```

---

## 6. Networking, `XHttp` & EA Blaze Integration Points (Community Servers)

If you are working on restoring online / FUT community server functionality (e.g., via an `XHttp` bridge):

- **Current SDK Networking Files**:
  - `sdk/src/kernel/xam/xam_net.cpp` — `NetDll_*` / `XNet*` / Winsock exports (currently offline/stubbed on Switch)
  - `sdk/src/system/xsocket.cpp` — guest socket abstraction
  - `sdk/src/kernel/xam/export_table.inc` — XAM ordinal export table
  - `sdk/src/kernel/xboxkrnl/xboxkrnl_crypt.cpp` — kernel crypto / `XeKeys*` stubs
- **`XHttp` (`XHttpStartup`, `XHttpOpen`, `XHttpConnect`, `XHttpSendRequest`, etc.)**:
  - On Xbox 360, `XHttp*` is statically linked from the XDK's `xhttp.lib` into `default.xex` / `CardsDLLzf.xex.dll` (not kernel exports), calling down into `NetDll_*` sockets.
  - To hook guest `XHttp*` functions or EA Blaze transport calls directly from C++, add `REX_HOOK(...)` bindings in `app/src/` (see `app/config/renut_hooks.toml` and `app/src/renut_app.h` for examples) and re-run `tools/post_codegen.py` so direct calls route through the hook.
- **`CardsDLLzf.xex.dll`**: Already statically recompiled and linked into the Switch NRO (Section 4), so FUT UI/logic is present out of the box once networking/HTTPS is bridged.
