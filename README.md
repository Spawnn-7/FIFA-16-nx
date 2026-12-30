<h1 align="center">FIFA 16 — Nintendo Switch port (deko3d)</h1>

An experimental native Nintendo Switch port of the Xbox 360 version of **FIFA 16** (2015).

It is not an emulator. The PowerPC code of the game's `default.xex` is statically recompiled to C++ with [ReXGlue](https://github.com/rexglue/rexglue-sdk) and compiled for the Switch. The game's Direct3D calls are drawn by [Renut](https://github.com/masterspike52/reNut)'s renderer on [plume](https://github.com/renderbag/plume)'s deko3d back end (the Switch's own graphics API, no Vulkan driver), the road [sa2-nx](https://github.com/ChanseyIsTheBest/sa2-nx) took for its 1.0.3.

> [!IMPORTANT]
> This repository contains **no game files and no code or data from the game**. You need your own copy of the Xbox 360 game. Everything made from it (the recompiled code, the translated shaders, the game folder) is made on your own computer.

- **Creator:** **[Spawnn-7](https://github.com/Spawnn-7)**
- **Contact / Bug Reports:** **[Discord (ikhattab)](https://discord.com/users/479652043603181602)** · **[Instagram (spawnn_0)](https://www.instagram.com/spawnn_0/)** · **[GitHub Issues](../../issues)**
- **Support / One-Time Donations:** **[Patreon Shop (No Subscription Required)](https://www.patreon.com/c/mostafakhattab/shop)**

---

## Status (`v0.2.0` Beta)

- **Tested & Working:** Handheld mode, menus, Skill Games, 11v11 Kick-Off gameplay, audio, and the `L3 + R3` in-game settings menu.
- **Untested So Far:**
  - Docked mode
  - 2+ players (local multiplayer)
  - Career Mode
  - Other tournaments & modes

### Reporting Bugs (With Logs)
If you run into a crash, freeze, or bug in any mode (especially untested modes above):
1. Inside `sdmc:/switch/fifa16-nx/`, copy `renut_ab.toml` over both `renut.toml` and `katamari.toml` to turn on full logging.
2. Play until the issue happens.
3. Grab `sdmc:/switch/fifa16-nx/logs/rex/rex_profile.log` (and `deko3d.log`) and send them via **[GitHub Issues](../../issues)**, **[Discord (ikhattab)](https://discord.com/users/479652043603181602)**, or **[Instagram (spawnn_0)](https://www.instagram.com/spawnn_0/)**.

---

## Controls & In-Game Menu

> [!TIP]
> **Press `L3 + R3` (click both analog sticks together)** at any time to open the **In-Game Menu** (graphics, sharpness, anti-aliasing, controls, and more).

| Button / Combo | Action |
|---|---|
| **`L3 + R3`** *(press both sticks)* | **Open / Close In-Game Settings Menu** |
| **`L + R + ZR`** | Open Switch Controller Applet |
| **`B`** *(bottom)* | Short Pass / Contain |
| **`A`** *(right)* | Shoot / Tackle |
| **`Y`** *(left)* | Lob Pass / Cross / Sliding Tackle |
| **`X`** *(top)* | Through Ball / Goalkeeper Rush |
| **`ZR` / `ZL`** | Sprint / Jockey (Triggers) |
| **`R` / `L`** | Finesse / Player Switch (Bumpers) |
| **`+` / `-`** | Pause / Select |

---

## Performance & Overclock Guide

> [!NOTE]
> Even when the FPS counter shows **60 FPS**, FIFA 16 runs in **slow motion on stock clocks** because the game is very CPU-heavy. **CPU overclocking is recommended** (using **Horizon OC** or **`sys-clk`**) for full-speed gameplay in `v0.2.0`.

| Setup | CPU | GPU | RAM | Experience |
|---|---|---|---|---|
| **Recommended** | **`1683 MHz`** | **`460 MHz`** | **`1331 MHz`** | Full-speed 60 FPS gameplay + smooth cutscenes |
| **Lower GPU** | `1683 MHz` | `307 MHz` | `1331 MHz` | Full-speed gameplay, but close-up cutscenes drop to ~22–36 FPS |
| **Stock Clocks** | `1020 MHz` | `460 MHz` | `1600 MHz` | Shows 60 FPS, but gameplay runs slower than real time |

- **4-Core Mode is required** (enabled when creating the Sphaira forwarder below).
- **Coming in v0.3:** Major CPU optimizations to bring full-speed gameplay closer to stock clocks.

---

## How to Install

You need your own Xbox 360 **FIFA 16 (USA: En, Fr, Es)** copy (`454109EE`, Media ID `34ABB71D`), **Title Update 2** (`tu0000000a_00000000`), optional **Squads & Assets DLC**, and **~8.5 GB** free on your microSD card.

1. Open the **[FIFA 16 NX Web Installer](https://spawnn-7.github.io/FIFA-16-nx-installer/)** *(runs locally in your browser — your files never leave your PC)*.
2. Select your FIFA 16 `.iso` (or extracted folder), your **Title Update 2** file, and *(optional)* Squads/Assets DLC, then click **Create the zip**.
3. Extract the zip directly to the **root** of your Switch microSD card (`sdmc:/switch/fifa16-nx/`).
4. Open **[Sphaira](https://github.com/ITotalJustice/sphaira)** → select `/switch/fifa16-nx/fifa16-nx.nro` → press **`X`** → **Install Forwarder** → set **Address Space: `39-bit`** and **CPU Cores: `4 (Advanced)`** → **Create Forwarder**.
5. Launch **FIFA 16 NX** from the HOME Menu! *(If you hit error `2345-0038`, turn off unused sysmodules like `sys-ftpd-light` in your overlay before launching.)*

---

## Support the Project

If you enjoy **FIFA 16 NX** and want to support future updates, you can leave a **one-time donation** (no monthly subscription required) on the **[Patreon Shop](https://www.patreon.com/c/mostafakhattab/shop)**.

---

## Credits & Legal

Built with **[ReXGlue SDK](https://github.com/rexglue/rexglue-sdk)** (BSD-3-Clause), **[devkitPro](https://devkitpro.org/)** (`devkitA64`, `libnx`, `deko3d`), **[reNut](https://github.com/masterspike52/reNut)** + **[plume](https://github.com/renderbag/plume)** (used with author's permission), **[renut_nx_ultimate_base](https://github.com/ChanseyIsTheBest/renut_nx_ultimate_base)**, **[brazuca-nx](https://github.com/xsaja/brazuca-nx)**, **[uam](https://github.com/devkitPro/uam)**, **[XenosRecomp](https://github.com/hedge-dev/XenosRecomp)**, and improvements from `renut-nx`, `sa2-nx`, `NetherSX2_nx`, `battd_nx`, and `bejeweled3-nx` / `zuma`. Full upstream notices are preserved in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

No affiliation with FIFA, Electronic Arts, Microsoft, or Nintendo. *FIFA 16* is a trademark of Electronic Arts Inc. Licensed under **GNU GPL v3** (see [LICENSE](LICENSE)).
