# FIFA 16 NX (`454109EE`, TU2 `0.0.2.10`) — Near-Exact & Runtime Census

Run: `out/pc_runs/cg13_match/cg13_match.log` (2026-12-29, 180 s, PC `RENUT=ON` Vulkan on base `4ed568fb`, `--renut_direct=false --banjo_late_input=false --f3_resolve_lock_readback=true`, live 3D match gameplay).

## 1. CG-13 (`BLUR_FPCR_ONE_MODE`)
- **Windows**: 17 windows of 10 s; ~297,013 flush-mode switches/s average (up to 710,367/s in-match), 149,919 FPU-mode regions/s.
- **Denormal hits**: 6 of 17 windows (at most 1,168 regions/s and 362 any-mode cold paths/s).
- **Non-selfcheck sites**:
  - `sub_8390BF38` (`renut_recomp.91.cpp:30741`, `vmulfp128`): 9,787 (39.7%)
  - `sub_825B7230` (`renut_recomp.253.cpp:2568/2754`, `vmulfp128` / `lfs`): 1,459 (5.9%)
  - `sub_83A51020` (`renut_recomp.174.cpp:31794`, `vmaddfp`): 480 (1.9%)
  - `sub_83A5BFB0` (`renut_recomp.366.cpp:32490/32407`, `stfsx` / `lfs`): 401 (1.7%)
  - `sub_82735E50`, `sub_82B3F6A8`, `sub_8383C0A0`, `sub_83A51178`, `sub_83A52A60`: <=16 each (0.1% total)
- **Verdict**: Keep `BLUR_FPCR_ONE_MODE=ON` on Switch for now (all major sites are filter/decay multiplies; huge ~710k `msr fpcr`/s saving on A57). Re-check if any audio/physics anomaly appears on console.

## 2. Near-Exact & Non-Exact Census Table

| Switch / Counter | Measured (180 s gameplay) | Verdict |
|---|---|---|
| `BLUR_NEAR_EXACT` #1 (sNaNs at float copy stores) | 390 | **OFF** |
| `BLUR_NEAR_EXACT` #2 (NaNs into float-to-int) | 0 | **Cleared** (off by default) |
| `BLUR_NEAR_EXACT` #17 (div-by-zero / `INT_MIN / -1`) | 0 / 0 / 0 | **Cleared** (off by default) |
| `BLUR_NEAR_EXACT` #41 (float compares with NaN) | 845 | **OFF** |
| `BLUR_NEAR_EXACT` #42 (vector max/min differing lanes) | 0 of 0 | **Cleared** (off by default) |
| `BLUR_NEAR_EXACT` #5 (int compares copying `XER[SO]=1`) | 0 | **Cleared** (off by default) |
| `REX_SSASR_PURE_FLUSH` (denormal singles via float copies) | 18,303 | **OFF** (small ints moved via float copies) |
| `SSASR_RELAXED_FLOATS` (single ops with non-single input) | 0 of 0 | **OFF** (requires user decision & guard run) |
| `renut_delta_layout_guard_looks = 32` | 32 clean looks (4096 groups, 111 changed, all marked): retired | **PASS** (XDK 2.0.21256 `d3d.h` layout exact) |
| `banjo_renut_snapshot_deltas_verify` | 212,174 draws checked, **0 differ** (4.2 chunks, 11.1 const groups/delta) | **PASS** |
| N18 census (`ssasr_tags_narrow`) | 0 staged draws with state tag (`tags: none`) | **OFF** (nothing to narrow) |
| Capture pool (`ssasr_capture_pool_mb = 64`) | 86 made, 0 deleted, 3.2 MB held | **PASS** (no churn) |
| `kernel_critsec_pcr_owner` verify | 20,926,458 checked, **0 differ** | **ON** (base default) |
| `kernel_handle_lookup_striped` (Port 401) | 6,540/s avg (55 blocked; 8,036/s & 92 blocked in-match) | **Census fine** (candidate for check run + toml) |
| `kernel_critsec_direct_futex` (Port 402, Switch) | 98/s avg (144/s in-match) | **Borderline/fine** (test on Switch A/B) |
| `thread_mutant_acquire_fast` (Port 403) | 0/s | **OFF** |
| `thread_event_pulse_exact` (Port 404) | PulseEvent 0.0/s, SignalObjectAndWait 0.0/s | **OFF** |
| `[audio] channels with sound` (config `00010001`) | FL 1860, FR 1860, C 1860, LFE 1860, RL 1860, RR 1860 | All 6 channels active (test `audio_speaker_config = 1` on console A/B) |
| `banjo_xma_frame_cache` | 8,453 answered / 6,651 decoded (56.0%), 24.0 MB, 6,651 evicted | **ON**, set `banjo_xma_frame_cache_mb = 64` |
| `sasrt_gpu_skip_inert_draws` | 325–2,686 / 10 s | **ON** (acts in gameplay) |
| `sasrt_gpu_skip_cull_both` | 0 (0 cull-both pipelines) | Keep ON until Switch logs cover all modes |
| `renut_edram_stencil` | off on PC (not deko3d) | Keep ON until Switch logs cover all modes |
| `renut_direct` (Port 1000+) | Stalls Messi loader on `true` | **OFF** (`renut_direct = false` required for FIFA 16) |
| `banjo_late_input` | 0 reads on swapping thread, 296 on another | **OFF** (`banjo_late_input = false` required for FIFA 16) |
| `f3_resolve_lock_readback` (Port 618 + Port 2023) | Reads back light-sample resolves; fixes dark pitch/stadium | **ON** (`f3_resolve_lock_readback = true` required for FIFA 16) |
