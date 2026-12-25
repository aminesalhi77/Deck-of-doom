# Deck of Doom UI Redesign — P3 Asset & Presentation Plan

**Status: COMPLETE — P3 is closed and retired as active work.** P3-01 implementation, behavioral checks, and composed software-renderer review are complete; all four size/motion suites now use the P3-aware source. All 12 contact sheets covering the 24 state-group composites were reviewed, and the expanded reference-led audit found no additional evidence-backed asset/FX gap. No further P3 implementation is planned. Suitable-hardware lighting/performance qualification and interactive scaled-desktop review remain independent P0 gates; this does not close P0 or accept the whole UI.

**Architecture supersession:** This plan records the retired 3D Summon gate plus contact-shadow/key iteration. Its 3D-light and contact-mask steps are historical, not instructions for the active runtime: current Summon selects an integrated plate with its gateway baked in and adds a bounded local 2D aperture bloom. See `assets/production/ASSET_MANIFEST.md`, `native/effects/README.md`, and W5 in `UI_REDESIGN_REMAINING_WORK_PLAN.md` for current guidance.

**Scope rule:** P3 may add original production assets or presentation code only for a named gap visible in a composed reference comparison. C/C++ is not a goal by itself. Any native work stays presentation-only, bounded, and optional where the GDScript fallback applies. Do not change game/save rules, prices, pity, reward sequencing, stable IDs, or input geometry.

## P3-01 — Ground the Summon Gate against its chamber plate

### Evidence and reason

Reference `ui-redesign-references/image-16.png` depicts the Verdant altar as seated in the chamber floor, with the portal framed by the environment. The P2 baseline `/tmp/deck-of-doom-p2/full-1920-normal-v6/17-04-summon-verdant-idle-1920x1080-normal.png` shows the correct chamber/profile and the repaired rune aperture, but the central 3D assembly is composited from a transparent 520×520 SubViewport. Its light group requested zero shadow maps, and transparent viewport rendering cannot cast its contact shadow onto the painted chamber plate. The plinth therefore lacked a grounded transition to that plate. This is a concrete lighting/compositing gap, not a need for four replacement models or another painted background.

### Narrow implementation

1. Generate one deterministic, text-free RGBA contact-shadow mask using a standalone C tool; keep the source tool in `tools/native/` and the runtime derivative in `assets/production/fx/`.
2. Draw the subdued mask behind the existing Summon SubViewport and above the chamber underglow. Keep it static in both motion modes and outside all hit rectangles.
3. Use the existing C++ `DeckLightRig` with a one-light budget for a low-energy directional key that casts a soft internal shadow within the 3D gate. Keep the core/rim fills unshadowed. Mirror the same bounded settings in the GDScript fallback.
4. Reuse the current arch, core, shader, particle profiles and chamber art. Do not introduce a new model, tier-specific duplicate, lighting sweep, or unrelated C++/C effect.

### Guardrails

- No text, card, price, odds, pity, button, hotspot or reference screenshot is baked into the generated asset.
- No gameplay, save, transaction, summon receipt, RNG, input, or modal behavior changes.
- One shadow-casting light is the maximum for this viewport. Keep the existing other decorative viewports at zero shadows; in particular do not tune the provisional Town/Arena `VIS-10` hardware-renderer question from SwiftShader results.
- If the new shadow clips, aliases, obscures the altar/controls, or makes the composition worse in either captured mode, revise or remove it rather than defending the implementation.

### Acceptance for this slice

- C generator builds with strict warnings and produces a deterministic 512×256 image with transparent edges and a bounded center alpha.
- Native smoke proves that only the requested Summon key receives the one-light shadow budget; fill lights remain unshadowed and the fallback uses the same bounded parameters.
- Summon smoke verifies the shadow asset and placement geometry, the single-light budget, and unchanged live odds/cost/pity/receipt/save behavior. Source order confirms underglow → contact mask → transparent 3D gate.
- Capture the six-state Summon suite at 1920×1080 normal and 1600×900 reduced with the software-Vulkan harness; compare the full-size gate composition against `image-16.png` and inspect cool and warm tiers. Completed. The full suite has now also been run from P3-aware source in all four size/motion cells and broad-composition-reviewed. This is software-renderer evidence, not target-GPU lighting acceptance.

### Implementation and review status (23 December 2026)

- `tools/native/gen_summon_contact_shadow.c` compiled with `-std=c11 -O2 -Wall -Wextra -Werror -pedantic -lm`; running the generator twice produced byte-identical PNG output. The mask is 512×256 RGBA with center alpha 79/255 and transparent corners.
- The native extension was rebuilt for both Linux x86-64 `template_debug` and `template_release`. All 16 `tests/*_smoke.gd` scripts and both helper probes passed, including `native_effect_smoke.gd` and `summon_ui_smoke.gd`; logs are in `/tmp/deck-of-doom-p3/smoke-logs/`. The Summon tests emitted a non-fatal ObjectDB cleanup warning at exit.
- P3-01 targeted captures remain at `/tmp/deck-of-doom-p3/summon-1920-normal-v2/` (6 frames) and `/tmp/deck-of-doom-p3/summon-1600-reduced-v2/` (6 frames), both with zero harness failures. Full P3-aware suites now cover all four cells: `/tmp/deck-of-doom-p3/full-1920-normal-v1/` (56), `/tmp/deck-of-doom-p3/full-1600-reduced-v1/` (55), `/tmp/deck-of-doom-p3/full-1600-normal-v1/` (56), and `/tmp/deck-of-doom-p3/full-1920-reduced-v1/` (55); all report zero failures. Every run uses commit field `966289a19b0a38fe411dc386d138201c9ef6f103`, runtime/test input digest `e93860bb0a085320318ccebc50000421604aa570553f73c42ffc6a2defdbc6a1`, custom Godot 4.7 Forward+ Vulkan, and SwiftShader CPU. All four idle tiers and the Verdant gate were reviewed in composed captures; all 12 contact sheets cover the 24 state-group composites across the four full suites and found no new coarse clipping/overlap blocker. Full-size Verdant Summon and Town Records frames were also inspected at 1920×1080 normal and 1600×900 reduced. The contact shadow and key make the portal assembly read more grounded, without visible hitbox/state changes in these views. Fine-print legibility is not signed off. The evidence audit did not justify another image/model/VFX/C++ slice. This remains software-renderer review only; target-GPU shadow appearance/performance and overall P0 acceptance remain open.

## Deferred work / decision gates

- Do not generate other images or models unless a separate composed screenshot demonstrates an asset-specific gap.
- Do not add global shadows or shadow maps to Town, Arena, Battle, Market, or every viewport. `VIS-10` remains unresolved pending suitable hardware.
- Do not add new VFX particles, shaders, or C++ animation code without a concrete readability or composition gap and a testable event contract.
- P3 is complete and retired as active work: the four-cell composition audit is done and no second asset/FX item was justified. Proceed to P4 regression/P0 review. Reopen P3 only if future composed evidence demonstrates a concrete asset-specific gap; keep the `VIS-10` hardware comparison and interactive scaled-desktop review as P0 gates, not as reasons for speculative art changes.
