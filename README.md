# Deck of Doom

A native **Godot 4 + C++17** dark tactical card-battler prototype. The current focus is original, working interfaces: an animated hub, a long campaign map, separate hero/unit collections, a scrollable shop, settings and a battle shell. **No GDScript, C# or JavaScript is used by the game.**

## Current UI

- **Home:** circular Campaign, Deck, Shop and Quick Battle destinations over an original illustrated environment; animated mist, embers, water glints and lantern flicker.
- **Campaign:** one `1080 × 2880` map with four biomes and 12 stages in horizontal rows. Scroll sideways for stages and upward for higher biomes; the camera follows selection.
- **Deck:** current six-unit loadout plus separate Heroes and Units collection sections. Both collections scroll; each rarity has its own frame and edge effect. Hero/unit artwork is deliberately deferred, so cards use faction symbols and dark backdrops.
- **Shop:** Featured, Currencies and Gifts sections in a scrollable page. Purchases are local prototype interactions; no real payments.
- **Settings:** audio sliders, VFX/particles, screen shake, reduced motion and fullscreen.
- **Battle:** basic turn-based combat, terrain bonuses, one swap per turn, enemy AI and evolution choices that affect stats.

Linux (including CachyOS) is the active test target. The desktop layout is the default on PC; Android retains a separate portrait layout and defaults to portrait orientation. An Android export has not been built or device-tested in this sandbox.

## Requirements

- Godot **4.3 or newer** (standard build, not .NET).
- A C++17 compiler (`gcc` or `clang`), `scons`, `git`, `curl` and Python 3.
- On CachyOS/Arch, the usual packages are `godot scons gcc git curl python`. Only install missing tools.

The project pins `godot-cpp` to the Godot 4.3 API branch commit `d5cc777a89d899665fb61f1650ef0dc0cf6488c4`. Setup downloads it to ignored `third_party/`; builds generate its bindings automatically.

## Run on Linux / Fish

From the repository root:

```fish
./scripts/run.sh
```

If Godot is not on `PATH`:

```fish
./scripts/run.sh /path/to/godot
```

Open a specific screen:

```fish
./scripts/run.sh -- --screen=campaign
./scripts/run.sh -- --screen=deck
./scripts/run.sh -- --screen=shop
```

The script downloads `godot-cpp` if needed, builds the native extension, refreshes asset imports and **launches the game directly**; it does not open the Godot editor. The default PC layout uses a wide 16:9 design, a top navigation bar and side-by-side screens. It adapts to the window size without stretching a portrait layout. Android uses the portrait layout and bottom navigation. To preview the portrait layout in a phone-sized window on Linux:

```fish
./scripts/run.sh --resolution 720x1280 -- --portrait
```

The PC version starts maximized; use `./scripts/run.sh --windowed` if you prefer a window. Use `-- --desktop` to explicitly select the desktop layout. `JOBS=2` can be set if a machine has limited memory. Opening `game/project.godot` in Godot is optional and is not required to play.

## Build and tests

```fish
./scripts/build.sh
./scripts/test.sh
./scripts/smoke.sh
```

`smoke.sh` launches Godot headlessly and verifies both desktop and portrait navigation, campaign/deck/shop scroll containers and rarity UI. Core tests use a standalone C++ executable and do not require Godot.

## Art and design

- `docs/UI_PLAN.md` — screenshot analysis, layout plan, scrolling, rarity and effects.
- `docs/ART_DIRECTION.md` — palette, assets and implementation notes.
- `game/assets/backgrounds/hub-world-desktop.webp` and `hub-world.webp` — original wide PC and portrait hub environments; `campaign-route.webp` — continuous biome map.
- `game/assets/ui/` — new button, panel, circle, rarity frames, card backdrop, glow and vignette assets.
- `art/reference/deck-of-doom-interface.png` — legacy battle reference, not the current menu reference.

Raw generated sources are ignored under `art/source/`; processed assets are committed under `game/assets/`. `scripts/process_assets.py` regenerates the procedural kit and import metadata (Pillow only). Fonts are DejaVu; their license is included under `game/assets/fonts/`.

## Project layout

- `src/core/` — engine-independent C++ battle rules.
- `src/` — native Godot UI, navigation, effects and extension registration.
- `game/` — Godot project, scenes, assets and extension configuration.
- `scripts/` — setup, build, run, test and asset processing helpers.
- `docs/` — design and implementation plan.

## Not implemented yet

- Hero/unit artwork (explicitly deferred).
- Full nine-card combat formation, complete campaign content, advanced AI, multiplayer and real monetization.
- Windows support and Android export/device verification (the portrait layout is implemented, but an Android build has not been tested here).
