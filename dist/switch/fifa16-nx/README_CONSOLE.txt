FIFA 16 NX v0.1 — Nintendo Switch Console Package
===================================================

Built from: renut_nx_ultimate_base @ 4ed568fb (Ports 988-2099), deko3d-only (no NVK).
Verified:
  - tools/fixed_ctx_check.py: 24,465 game functions, 0 change x27, 0 host calls without RexGuestCall
  - All 441 FIFA 16 shaders embedded (deko3d_glsl.bin)
  - All 3 TU2 DLLs statically linked (CardsDLLzf, powdllzf, FootballCompEngzf)
  - PC Vulkan 3D match gameplay verified with sunlit pitch/stadium lighting (f3_resolve_lock_readback = true)

SD Card Layout (/switch/fifa16-nx/)
-----------------------------------
Copy the following onto your Switch SD card:
  sdmc:/switch/fifa16-nx/fifa16-nx.nro   (from this package)
  sdmc:/switch/fifa16-nx/renut.toml      (shipped config; or rename renut_play.toml / renut_ab.toml)
  sdmc:/switch/fifa16-nx/game/           (your extracted FIFA 16 USA ISO files)
  sdmc:/switch/fifa16-nx/update/         (your extracted TU2 tu0000000a_00000000 files)

What to Test on Console
-----------------------
1. Launch fifa16-nx.nro via Homebrew Menu (full RAM / title override mode, NOT Applet mode!).
2. Verify boot -> EA Sports video -> Messi title screen -> Main Menu -> Kick Off -> 3D Kit Select -> Skill Game -> 3D Match.
3. Check pitch/stadium lighting, player kits, audio, and controls.
4. Check sdmc:/switch/fifa16-nx/shader_misses/ — if any new shaders appear in menus/modes we haven't visited yet, send them back to be added to the shader package.

How to Capture a Console Profile (for Hot Functions + PGO)
----------------------------------------------------------
1. Replace renut.toml with renut_ab.toml (sets switch_profile_stacks = true, prototype_report_seconds = 10).
2. Play 2-3 minutes of a 3D match (Kick Off).
3. Copy back sdmc:/switch/fifa16-nx/logs/rex/ (both the main .log and rex_profile.log) and sdmc:/switch/fifa16-nx/cache/ (pipeline_list.bin / deko3d_variants.txt for the offline DKSH cache).
4. Map profile samples to source lines using out/switch_package/renut.elf (kept outside git).

Credits
-------
Renut's renderer (masterspike52, reuse permitted), renut_nx_ultimate_base and its ported fixes,
renut-nx, brazuca-nx (xsaja), sa2-nx, NetherSX2_nx, battd_nx, bejeweled3-nx / zuma ports. GPL-3.0.
