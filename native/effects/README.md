# C++ effects GDExtension

Deck of Doom's gameplay, rules, saves and UI routing remain GDScript. This directory implements presentation-only C++17 FX cores and a Godot 4.7 GDExtension adapter: impact sparks, atmosphere sampling, arcs, screen shake, rarity beams, springs, deterministic offer sampling, and a native 3D light factory with per-viewport shadow budgets. C++ receives only visual parameters; it cannot change combat state or grant rewards. The desktop keeps GDScript fallbacks for optional native motion/light helpers so gameplay does not depend on the extension.

## Installed target

- The repository includes `bin/libdeck_effects.linux.template_release.x86_64.so`, a Linux x86-64 build used for both debug and release configurations. Source and reproducible build instructions are included. This is a deliberately committed runtime artifact so that the intended Linux PC build can load without compiling on first open.
- `deck_effects.gdextension` targets **Godot 4.7 or newer**. Other OS/CPU targets are not supplied yet and require matching builds and descriptor entries. Opening the project on an unsupported target can report a missing compatible GDExtension library; the fallback does not suppress Godot's loader error.
- The `thirdparty/godot-cpp` submodule is pinned to a specific commit with a 4.7 API description. Initialize it before rebuilding: `git submodule update --init thirdparty/godot-cpp`.
- A source-built rendererless Godot 4.7 passed the native GDExtension and desktop integration smoke tests. A fresh headless editor import also completed, though the minimal editor reports missing fontconfig. One earlier import of the existing cache aborted on shutdown; a subsequent editor run and fresh-project import exited successfully. Real GPU rendering, the effect's appearance, audio and native compatibility on actual CachyOS still need verification.

## Rebuild on Linux x86-64

Install a C++17 compiler, Python and SCons, initialize the submodule, then from the repository root:

```sh
scons -C native/effects platform=linux target=template_release arch=x86_64 build_profile=build_profile.json -j2
```

Only the Linux x86-64 binary is currently included; rebuild from source for another ABI or platform. `build_profile.json` limits the Godot C++ bindings while retaining the base classes needed by the bindings themselves.

Standalone native core test (build output outside the repository):

```sh
c++ -std=c++17 -Wall -Wextra -Werror -pedantic native/effects/impact_burst.cpp native/effects/test_impact_burst.cpp -o /tmp/deck-impact-test
/tmp/deck-impact-test
```

After importing the project in Godot 4.7, run `godot --headless --path . --script res://tests/native_effect_smoke.gd` and the other smoke tests. Only read spark indices below `count()`; the adapter safely returns zero for invalid indices. Reduced motion emits one stationary fading marker. Visual review must verify legibility and non-motion feedback.

## Living-world atmosphere

`DeckAtmosphereEffect` is a presentation-only C++ GDExtension class returning bounded cloud drift, light-ray drift and a gentle brightness value from elapsed time and page offset. Reduced motion returns fixed values. The desktop uses those values to draw transparent image layers and localized lights; this does not implement physical light propagation or gameplay logic. The Linux x86-64 binary was rebuilt for this change. The atmosphere smoke test checks movement, reduced motion and intensity bounds; actual rendering and performance still need visual testing.

The atmosphere class also samples a bounded set of slowly drifting ember positions and opacity. It returns no moving embers in reduced-motion mode and safely rejects invalid indices. The desktop clips their transparent glow sprites to the world viewport. These are visual cues only; no simulation state, rewards or RNG are changed.

`DeckAtmosphereEffect.sample_water_glint` supplies bounded, deterministic offsets and opacity for decorative river highlights. Its reduced-motion result is stationary, invalid indices return zero, and it has no knowledge of game rules. Godot places the transparent glints at image-space anchors and clips them to each panel and the world viewport. This is an initial visual effect rather than a fluid simulation or GPU shader.

`sample_lantern` gives each of nine artwork-anchored light sources a separate slow, low-contrast brightness curve; reduced motion fixes each light at a constant value. Invalid indices return zero. These are decorative alpha glows, not physical lighting or shadows. An additional faint cloud layer samples the existing C++ atmosphere at a different phase to create depth.

## Native viewport lights and shadow budget

`DeckLightRig` creates actual Godot `DirectionalLight3D` and `OmniLight3D` nodes in C++ for the Town Records, Arena, Battle, and Market-showcase viewports. Light colors, energies, ranges, positions, and rotations are passed from authored profiles; this does **not** tune the provisional Town/Arena `VIS-10` brightness observation. `begin_group(max_shadow_lights)` resets a strict per-viewport quota (0–2), and a granted preview shadow gets bounded bias, opacity, blur and distance settings. Decorative preview viewports retain a zero-shadow budget unless their own bounded light profile requests a shadow. The GDScript fallback mirrors the same settings and quota. Energies and ranges are finite-clamped.

The current Summon presentation selects one of four owner-approved world plates in `assets/production/summon/backgrounds/`; every plate already contains its gateway. A transparent 520 × 520 2D SubViewport uses `summon_aperture.gdshader` to re-sample only the chosen plate's source-space aperture crop, with an explicit clock for restrained UV flow and rarity-tinted washes. It does not composite a separate doorway or chamber. A low-energy aura, one tier-tinted additive radial bloom sprite, three orbit sprites, and a capped mote pool sit in that viewport; the bloom reuses `world/light-glow-alpha.png` with scale clamped to 2.0–2.9 and alpha to 0.06–0.16. It is a local 2D CanvasItem effect, not HDR/post-process glow or a physical light, and is static under reduced motion. Subtle haze, aperture spill, floor glow, and reflection streaks are drawn in the parent 2D presentation. `DeckSummonPortalEffect` supplies bounded tier-specific particle, ring, and glow samples and receives presentation parameters only—it cannot access summon pools, rates, saves, or combat. Reduced motion parks shader/C++/environment clocks and rearms the transparent viewport for one static frame. No 3D portal mesh, camera, or light is constructed. `tests/summon_ui_smoke.gd` checks the four plate mappings and source dimensions, UV crop and shader texture binding per rarity, 2D-only tree, bounded bloom/effects, reduced-motion refresh, and unchanged summon state. Normal/reduced 1600 × 900 composition is captured on SwiftShader, including the bloom; explicit visual sign-off and target-device performance review remain open.

## Pass-7 motion adapters

`DeckArcMotion` wraps the pure `arc_motion` core: a quadratic-bezier screen arc with lift, spin, scale pop and end-fade used for coin flights and elemental projectiles. Reduced motion freezes every sample to one mid-flight pose. `DeckShakeField` wraps `shake_field`: a dual-frequency decaying shake envelope whose offsets are exact zero when reduced motion is set or the field expires. Both adapters receive only coordinates, time and the reduced-motion flag; the desktop falls back to an identical GDScript implementation when the extension is unavailable. Standalone core test: `c++ -std=c++17 -Wall -Wextra -Werror -pedantic native/effects/arc_motion.cpp native/effects/shake_field.cpp native/effects/spring_motion.cpp native/effects/frame_beam.cpp native/effects/test_motion_cores.cpp -o /tmp/deck-motion-test && /tmp/deck-motion-test` (prints `MOTION_CORES_OK`). The `.so` in `bin/` was rebuilt for this change (Linux x86-64).

## Rarity frame light on every card surface

`ImpactBurst` (C++, `impact_burst.cpp`) throws the physical spark shower for **every battle strike**: melee and ranged, for all five attack elements (neutral steel, fire, frost, poison, lightning). The desktop starts it at the struck card in the attack's element colour and draws the returned spark positions over the battle floaters; damage-over-time ticks are guarded out so status stays a colour burst, not a strike. `arc_motion` already flies the ranged projectiles per element.

Both C++ cores are rendered as **textured sprites, never canvas vector drawing** (the old `draw_line`/`draw_circle` frame beam and spark dots are gone): `fx_director` pools additive glow sprites under a new `frame_glow.gdshader` (modulate-tinted, breathing) for the frame-chase light, and tinted `fx-spark.png` sprites for the ImpactBurst shower. Desktop only registers frame rects + the current draw transform, so the light follows page offset, hover and summon-reveal tilt/scale exactly.

The Summon `PortalChoreography` core is also independently testable without Godot:

```sh
c++ -std=c++17 -Wall -Wextra -Werror -pedantic native/effects/portal_choreography.cpp native/effects/test_portal_choreography.cpp -o /tmp/deck-portal-test
/tmp/deck-portal-test
```

It prints `PORTAL_CHOREOGRAPHY_OK` after checking bounded rarity profiles, motion sampling, reduced-motion freezing, and tier clamping.

`FrameBeam` (C++, `frame_beam.cpp`) is the card's own rarity light: a glow head running the frame rectangle with a fading trail, speed/brightness/width scaling with rarity tier 1..5 (legendary runs dual heads) and a static glow under reduced motion. The desktop draws it with `_draw_frame_beam(rect, rarity_color, _rarity_tier(rarity))` on **every** card surface: deck grid, deck detail panel, deck hero panel, collection/codex, battle slots, the summon vault pool cells, and the summon reveal cards — so a card is always portrait + frame + rarity light together. The class is presentation-only: it receives a tier, a clock and the reduced-motion flag, never game state.
