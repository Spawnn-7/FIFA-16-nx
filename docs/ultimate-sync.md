# Ultimate Base Sync Log — `fifa16-nx`

- **Base repo**: `C:\EveryThing\Switch\renut_nx_ultimate_base` (read-only)
- **Current synced commit**: `4ed568fb` (Ports 988–2099, synced 2026-12-29, local commit `9cd6492c` + build fixes `1be95efd`)
- **Recurring sync schedule**: Every 2 days at 09:00 (`sync fifa16 with the ultimate base` following `docs/syncing-a-port-prompt.md`).

## Sync History
- **2026-12-29 (`4ed568fb`)**:
  - Clean 3-way merge of Ports 988–2099.
  - Updated XDK 2.0.21256 device offsets in `d3d.h`, `d3d_native.h`, `d3d_native_setters.h`, `queued.cpp` (`kDeltaReadChunks.count == 41`), and wired `sub_83790018` to Port 1092's `RENUT_D3D_OCCLUSION_BATCH_GETDATA`.
  - Enabled Port 618 + Port 2023 (`f3_resolve_lock_readback = true`) for bright in-match pitch/stadium lighting.
  - Set `renut_direct = false` in FIFA 16 tomls (base default `true` stalls FIFA 16's multi-threaded loader).
  - Verified Switch deko3d NRO (`26.93 MB`, `fixed_ctx_check`: 0/0 across 24,465 functions) and PC Vulkan 3D gameplay (`60,836` draws/10s, `0` verify differences, `delta layout guard` retired cleanly).
