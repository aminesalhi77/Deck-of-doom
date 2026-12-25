# Performance baseline and current target

## Target and caveats

The requested target is desktop and mobile, with web/browser excluded. As a working low-end Android floor, use **Android 10+, 2 GB RAM, a quad-core Cortex-A53-class CPU around 1.5 GHz, an entry-level OpenGL ES 3.0 GPU, and a 1280×720 output**. The performance goal remains 60 FPS (16.7 ms/frame). This is a deliberately provisional hardware class, not a claim about a named handset; validate the exact floor once a physical or remote device is available.

This repository is still PC-first: its design viewport is 1920×1080, the checked-in GDExtension binary is Linux x86-64 only, and there are no Android/iOS export presets. This work does **not** establish Android/iOS support or prove 60 FPS on a phone. A real Android export and low-end-device GPU/frame-time test remain required; do not interpret headless measurements below as an “all devices” result.

## Baseline environment

Measurements were taken in the Arena Linux x86-64 sandbox with Godot 4.7 custom build, an Intel Xeon @ 2.60 GHz exposed as 2 logical CPUs, and headless/dummy rendering. These are useful for repeatable CPU and import checks, not GPU performance or mobile-device claims.

### Main-scene startup / first use

Command:

```sh
godot --headless --path . --script res://tools/profile-desktop-startup.gd
```

Observed across two runs:

- Main-scene resource load: **3,968–4,707 ms** (the first run was colder).
- Scene instantiate: **1.7–2.0 ms**; ready: **6.2–6.3 ms**.
- Maximum process RSS on the repeat run: **367,296 KiB** (~359 MiB), measured with Python `resource.getrusage`; no GPU allocations are included.
- First-use async texture readiness for the eight probed assets: **82.7–146.3 ms** in the repeat run.
- Historical first construction of the previous 3D Summon viewport: **42.9–59.4 ms**. That figure does not describe the current 2D portal. A single current 2D spot sample is recorded below; it is not comparable to the two-run dummy-render baseline.

This profile loads the desktop scene headlessly. It is not an interactive frame-time capture.

**Historical separate-art Summon spot sample (superseded):** an earlier one-run probe measured standalone `portal-verdant.png` and `summon-chamber-verdant.png` textures and a 2D viewport. Those separate doorway/chamber assets are no longer loaded by the active Summon path; retain the old measurements only as provenance, not as a current performance baseline.

**Integrated-plate Summon spot sample (2026-12-25; one headless run):** the profile helper probes `summon/backgrounds/verdant-uncommon.png`, the selected integrated world plate. With `/tmp/godot-src/bin/godot.linuxbsd.editor.x86_64 --headless`, its lazy request returned the fallback in **0.233 ms** and the plate was ready after **16 frames / 110.328 ms**. First Summon viewport construction was **4.646 ms** in this run, after the plate had been warmed; scene resource-load time was **4,388.635 ms**. This run includes the new single additive bloom Sprite2D in the existing 520 × 520 effects viewport, but the profile measures startup/resource readiness and viewport construction—not the bloom's render cost. It used Godot 4.7 custom build and dummy headless rendering; this is a one-run spot check, not a before/after comparison, GPU frame time, low-end-device result, or FPS claim.

### FX update-loop CPU microbenchmark

Command:

```sh
godot --headless --path . --script res://tools/profile-fx-updates.gd
# GDScript arc fallback, representative of a build without the native extension:
godot --headless --path . --script res://tools/profile-fx-updates.gd -- --fallback
```

Each timed iteration advances a synthetic, saturated pool: 12 flights, 14 bursts, 8 glows, 12 pings, and 4 dissolves. Seven samples of 8,000 updates follow a 1,000-update warmup.

| Arc path | Median CPU time/update | Mean CPU time/update |
|---|---:|---:|
| Linux native arc | 420.0 μs | 427.4 μs |
| GDScript fallback | 440.3 μs | 447.5 μs |

A trial removal of duplicated pool arrays plus in-place flight traversal measured 434.8 μs native and 448.4 μs fallback. That small change was within run-to-run variation and did not demonstrate an improvement, so it was reverted. This avoids keeping an optimization that the profile did not support.

This microbenchmark excludes rendering, the rest of the desktop `_process` work, GPU/driver costs, and mobile thermal behavior. It is a CPU regression probe, not a game FPS result.

## Portrait texture import budget

The 171 production unit portraits are source PNGs totaling **427.6 MiB**. Before this change, all imported at full dimensions (mostly 896×1200) with lossless mode and no size cap. Their total source pixel area is **183,803,904 pixels**, or an estimated **701.2 MiB** of decoded 8-bit RGBA texels (pixel area × 4; this is an estimate, not measured process RSS).

The versioned `.import` settings now cap the longest imported side at **768 px**, while keeping lossless mode and leaving every source PNG untouched. Across those source dimensions this yields **74,919,168 imported pixels**—an estimated **285.8 MiB** of RGBA texels, a **59.2% reduction** in the unit-portrait pixel budget. A representative isolated Godot 4.7 import produced the expected **428×768** texture from the 768×1376 `wayfarer.png` source.

Godot must reimport these textures for the cap to take effect. The full project import was not run in this environment; the import smoke test checks the committed settings for all 171 portraits, and one representative isolated import was verified. The size cap is a data/memory optimization; visual sharpness and GPU frame time still need review on target screens/devices.

Run the import-setting regression check with:

```sh
godot --headless --path . --script res://tests/portrait_import_smoke.gd
```

## Remaining validation

- Run an Android export on a physical or remote device matching the selected 2 GB / Cortex-A53-class / 720p floor; no Android runner or handset is attached to this sandbox.
- For iOS, set a separate low-end floor and export target; the Android profile does not cover iOS, and no iOS export is configured. Windows/macOS builds also need validation beyond the current Linux-only native binary.
- Capture interactive p50/p95/p99 frame times and peak memory during sustained play at the 60 FPS target, including battle, Campaign, Market, Summon, and rapid page changes.
- Review capped portrait sharpness and texture-cache behavior on a real phone. No fresh rendered capture or mobile run was available for this change.
