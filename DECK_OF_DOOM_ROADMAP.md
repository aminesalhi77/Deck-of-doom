# Deck of Doom — production roadmap

## Mission and non-negotiable direction

Make an original, complete and maintainable fantasy card-battle game, first for PC/Linux (including CachyOS) at a 1920×1080 design size, then adapt it to phones. The reference is a research source, not an instruction to copy art, audio, code, exact layout or unsupported rules. GDScript owns game logic; use Godot effects/shaders and optional C/C++ when justified, not a native UI replacement. Target Godot 4.7 and validate on that version.

The user wants the atmosphere and richness of the reference while retaining original assets and a polished interface. Use bottom navigation—not a left rail. For now, do not generate or display hero or unit portraits: use empty frames. Preserve `assets/backgrounds/main-left.png` and `main-right.png` as two separate files. Keep and consult the eight user screenshots in `reference/` and the approved battle concept; do not claim the current interface has been accepted.

## What 'playable' means

A player can start the game, understand navigation, assemble a legal deck from an owned collection, choose an unlocked campaign encounter, play a battle with meaningful decisions, see a clear outcome, claim rewards once, improve their collection and continue or replay. Closing and reopening preserves their progress. The entire loop is coherent and testable in an actual graphical build—not just a collection of disconnected screens, automated battles or a headless test.

This is the **first complete playable milestone**, not a claim the final game or all long-term systems are finished. Later work expands depth, content, accessibility and polish.

## Current baseline and honest gaps

- The PC desktop currently uses a bottom bar (not a left rail), original character portraits, custom navy/gold surfaces and original FX. Some world destinations still open an unavailable screen. The portrait use conflicts with this roadmap's older empty-frame requirement; this pass does not change portrait policy or add portrait art.
- Active battle uses six field cards and three reserves per side. The player clicks a living friendly card and then an occupied enemy card; the enemy responds automatically, with no Attack/Guard/Swap/Rally action buttons. Cards do not reposition between field slots. This is a playable tactical slice, not proof of campaign balance or final visual acceptance. The hero-protection target in `GAME_RULES.md` conflicts with current targeting code and remains undecided.
- Existing save data and equipment behavior still need migration planning. In particular, do not collapse multiple legacy items associated with a character when introducing item instances.
- `project.godot` now declares Godot 4.7 and uses GL Compatibility. Earlier rendererless 4.7 smoke results are recorded below; they do not establish rendered appearance, audio, or target-platform compatibility. No Godot executable is currently available on PATH in this workspace.
- Reference research has real uncertainty: C# stubs, incomplete ISIL and exported hierarchy names do not prove exact reference mechanics, prices, rates, layout or motion. Record original game decisions distinctly.

## Production principles

1. **Work in vertical slices:** each phase ends in a demonstrably working result, not just a large unused framework.
2. **Assets before implementation for each slice:** establish the visual purpose, create or prepare individual original assets, inspect them, and decide how they compose. Do not require the entire game's final asset library before any gameplay can start; refine and replace assets as tested.
3. **Design, implement, verify:** acceptance criteria below must be satisfied on the target engine where possible. No claim of graphical quality based on headless tests.
4. **Data and rules first:** card definitions, owned instances, deck legality and battle state are separate from UI nodes. GDScript owns rules, deterministic RNG where required and save transactions.
5. **Effects are feedback:** animations, sound and lighting consume state/events; they never independently award rewards or mutate combat stats.
6. **Preserve access:** keyboard/mouse navigation, legible contrast, reduced-motion support and non-color-only states. Do not treat phones as a stretched PC screenshot.
7. **Study just in time:** research screen links/motion before implementing those routes, and abilities/equipment before implementing their mechanics. Note unknowns rather than blocking the project indefinitely.

## Phase 0 — production foundation and asset direction (started)

**Goal:** one agreed production plan, clear constraints, a small original asset direction and a safe baseline before changes to the game.

- Maintain this roadmap, detailed research in `reference-research/` and game decisions in `GAME_RULES.md`/`rules/`.
- Inventory existing scenes, imports, code, saves and tests. Preserve prior work and avoid copying the submodule reference into the main repository.
- Establish design tokens: dark steel/stone foundations, restrained aged metal accents, legible text, muted cool world atmosphere, bright effects only where meaningful. Individual assets must be evaluated together in the real game.
- Create a single original button surface, deck icon, fog texture and simple GLB environmental object as initial **candidates**. Check transparency, nine-slice suitability, scaling, compression and actual rendering before acceptance. A single image must not become a whole UI mockup. No portraits.
- Obtain and verify Godot 4.7 and the required rendering/audio environment before claiming target compatibility. If unavailable, identify the blocker and continue work that can be verified honestly.

**Exit:** roadmap and asset manifest exist; current limitations, save approach and next task are clear. Asset candidates and a blockout do not by themselves establish a polished art style.

## Phase 1 — PC interface and navigation foundation

**Research first:** inspect reference window declarations and actual callers for the hub, bottom bar, collection, campaign, battle and results. Map only evidenced links; mark inferred or unresolved edges. Do not infer exact pixel positions from hierarchy names alone.

**Asset preparation:** design a consistent family of separately generated bottom-navigation icons, button frames/states, panels and subtle environmental overlays. Prepare alpha/masks as needed; create no portraits. Retain the two separate world backgrounds.

**Implementation status:** the active PC desktop already has a five-destination bottom bar, original custom-drawn surfaces, and reduced-motion-aware world/battle FX; do not repeat the left-rail replacement. Remaining Phase 1 work is real-renderer/resizing/accessibility review, explicit route/back validation, and unavailable-destination clarity. The empty-frame/no-portrait acceptance still conflicts with the portraits in active code; do not alter or expand portrait art until that project-direction conflict is resolved.

**Exit:** on actual Godot 4.7 PC, hub and available routes are reachable by mouse/keyboard, bottom navigation and back work, no portraits appear, no left rail remains, motion can be reduced, and existing data is preserved. Verify visually at 1920×1080 and at a smaller window size.

## Phase 2 — collection and deck

**Assets:** original empty card frames and rarity treatments, readable card stat/role icons, selection and disabled states; no portraits. Evaluate visual clarity at actual card sizes.

**Implementation:** distinguish character definition IDs from owned instance IDs, provide collection and deck selection, display slot limits and validation, and preserve deck order/ownership in saves. Decide starting content and exact legal deck size as our game design, not a guessed reference rule. Ensure creature/construct/nonhuman character data is supported without assuming human portraits.

**Exit:** create/edit/save/reopen a legal deck; illegal decks produce actionable errors; old saves migrate or fail safely with backup; keyboard and mouse work. Automated tests cover repeated IDs, instance ownership and migration.

## Phase 3 — battle that needs decisions

**Assets:** original battlefield background/board elements, empty card frames, target/selection indicators, health/shield bars, action controls and initial impacts. Incorporate the approved concept as direction while checking a running 1920×1080 screen.

**Implementation:** select a practical original board/slot arrangement with clear positions; implement turn state, legal actions, target selection, combat resolution, enemy behavior, victory/defeat and a readable event log. Decide all currently unknown formulas explicitly in game rules. Separate simulation and event playback, so skipping effects cannot alter results. Cover no-target, empty board, simultaneous outcomes and retreat cases.

**Exit:** a player can make consequential choices against a deterministic/testable opponent; battle ends reliably and results are correct. Automated rules tests and real graphical playtesting both pass on Godot 4.7.

## Phase 4 — campaign, rewards and persistence

**Assets:** original campaign nodes, stage states, reward icons and outcome panels; produce assets individually before implementing the associated screens.

**Implementation:** unlock stages, start the selected encounter, commit result and reward exactly once, return to campaign, display changed balance/collection, save atomically and load safely. Clarify losses and replay rewards as original rules. Protect against double clicks, interruption and duplicate result callbacks.

**Exit:** complete the full loop in 'playable' definition, restart and verify saved results, replay and loss cases. Test interrupted writes, migration and duplicate reward attempts.

## Phase 5 — progression, equipment and abilities

- Define progression values, costs and balance as explicit original data. Add item-instance/slot identity, valid equip/unequip, upgrades and save migration; preserve legacy multiple-item assignments.
- Build a small, useful, fully specified set of ability and status types before expanding the library. Document trigger ordering, duration boundaries, stacking and interactions; test each against the event model.
- Integrate upgrade/equipment screens and meaningful choices into the loop. Use original icons/effects and ensure rules work when VFX/audio are disabled.
- **Exit:** improvements persist and affect combat according to documented rules; no duplicated/lost items or unsupported claims about reference formulas.

## Phase 6 — summoning and collection growth

- Define original pools, currencies, costs, acquisition and any guarantees openly; do not invent reference rates. Separate preview, confirmation, atomic transaction and reveal.
- Create original gate/portal, effects and reveal assets individually; for now results still use empty character frames. Support skip and reduced motion with the same transaction results.
- **Exit:** insufficient funds never deduct; a confirmed transaction grants exactly once, persists and restores after interruption; pools and displayed probabilities match code.

## Phase 7 — presentation, content and release readiness

- Expand encounter variety, factions/creatures, audio, effects, atmospheric motion and original environmental models. Add portrait work only after user approval lifts the current restriction.
- Profile on Linux/PC, tune GPU particle counts and UI compositing, test readability and accessible settings. Verify sound mixer behavior, save reliability and pause/skip/cancellation.
- Address settings, onboarding, error handling, localization readiness, packaging, license/provenance and release notes. Add phone-specific layouts and input after the PC foundation is sound.
- **Exit:** a reproducible target build with documented platform checks, full-playthrough testing, known issues and no misleading claims of feature completion.

## Asset workflow and initial candidates

See `assets/production/ASSET_MANIFEST.md` for filenames, status, caveats and the first asset batch. Generated image candidates have black backgrounds, not alpha; they need intentional processing or a compatible blend mode, and cannot simply be dropped on arbitrary UI. Their visual suitability remains unvalidated in-game. The first GLB is a deliberately simple original low-poly pedestal blockout, not a finished model; verify import, scale, normals and material in Godot 4.7 before use.

For every asset: specify purpose → create one individual asset → inspect image/model → check transparency, resolution, edges, style and licensing/provenance → integrate → test in context → accept/revise. Where user preference requires it, obtain review without presenting whole-menu composites as asset deliverables. Never use reference assets directly.

## Verification checklist for each phase

- Record design decision and its evidence/uncertainty. Confirm constraints still apply.
- Review code/asset changes and preserve saves. Run relevant rule and navigation tests; add regressions for failures.
- Run on Godot 4.7 with a real renderer on target Linux when available; inspect scaling, colors, motion, keyboard, sound and scene transitions.
- Report what is actually working, what was tested, what could not be tested, and remaining work. Never equate a generated asset or a plan with a finished system.

## Immediate next batch

1. Map reference hub/collection/campaign/battle/result links and inspect current desktop input/screen ownership.
2. Create the remaining individually designed bottom-navigation icon and state candidates; prepare compositing-friendly assets and verify at target sizes.
3. Implement coordinated bottom navigation and empty portrait placeholders while preserving save data and existing working flows.
4. Run available tests and arrange real Godot 4.7 visual verification; clearly report any tooling blocker.

### Progress update: PC hub follow-up

The first four navigation icons have prepared alpha derivatives and are wired into the bottom bar; a low-opacity fog derivative and widened world viewport are wired into the desktop hub. Marker coordinates are shared between rendering and input. These changes have **not** had a real-engine graphical review; generated image masks may need retouching. Other desktop pages still retain the old wide left margin, so full-width layout remains unfinished. A Godot 4.7 stable source build was attempted when the official binary download failed, but it did not finish within the command limit; no Godot 4.7 tests have passed yet.

### Progress update: Godot 4.7 and centered desktop pages

A local custom **Godot 4.7 stable** editor was compiled from the official source with X11, Wayland, Vulkan, OpenGL and audio backends disabled. Headless asset import (including the blockout GLB), project startup, and the desktop, hub, battle and progression smoke tests were run. The build exposed two GDScript type-inference errors in `desktop.gd`; these were fixed, and all four suites passed after the desktop changes. The editor import printed errors about missing system-font support because this particular build has fontconfig disabled, so this is not a clean graphical/editor validation. These headless checks do not validate rendering, audio, model appearance or the target Linux desktop environment.

The non-hub desktop pages are now centered as a group with matching input/hover coordinate translation, instead of retaining the former left-rail offset. This is an incremental layout correction, not a complete responsive redesign or visual-quality approval. Battle results were moved above the bottom bar. Next: test the composition with a real renderer and continue the planned functional game systems.

### Progress update: first tactical battle action

The current one-front-card battle now provides an original Attack/Guard decision: guard spends the action and halves the next enemy direct strike, rounding up, with clear frost, damage-over-time, retaliation and expiration behavior documented in `GAME_RULES.md` §28. Desktop buttons and Space/G shortcuts are wired to the action. This is a small functional step toward meaningful combat, not the planned multi-card board/targeting system. Godot 4.7 rendererless smoke tests cover the new rule; graphical review and balance testing remain outstanding.

### Progress update: tactical swap and C++ effect boundary

The one-front-card battle has a second GDScript choice, Swap (S), with a turn cost, status interactions and reserve state preservation documented in `GAME_RULES.md` §29. This is not a multi-slot battlefield. Game logic and saves remain GDScript.

`native/effects/` now contains a C++17 impact-burst simulation and standalone tests. It is deliberately isolated from game state and is not yet a Godot extension or connected to a renderer; existing GDScript presentation remains in place until a safe bridge exists. Next native-effects work: pin a compatible Godot 4.7 binding/interface, integrate/build an extension for target platforms, ensure graceful fallback, then test visuals and performance with an actual renderer. Do not move game rules into the extension.

### Progress update: Godot 4.7 C++ GDExtension installed

The native impact effect is now exposed through `DeckImpactEffect` in a Linux x86-64 Godot 4.7 GDExtension. `thirdparty/godot-cpp` is pinned as a submodule; the runtime `.so`, source, narrow build profile and rebuild instructions are included. The desktop attack cue calls this presentation-only effect and clears it on exit; GDScript remains authoritative for all game logic. A class-missing fallback preserves gameplay, although unsupported platforms can still receive a Godot loader error until their native build is provided. Fresh headless import, native extension, desktop, battle, hub and progression smoke tests succeeded on a custom rendererless 4.7 build. One earlier editor import aborted at shutdown and the minimal build reports missing fontconfig; no visual/GPU/audio/CachyOS compatibility claim is made.

### Progress update: reserve preview and save protection

The desktop battle shows the next reserve's name and current Strength below the action buttons; the presentation receives a copied snapshot and cannot mutate battle state through it. Save writes now use a same-directory temporary file and rename after a successful flush. Invalid or newer-version saves are protected from automatic overwrites and the desktop displays a warning. Covered mutations now roll back when writes fail; concurrent writers, durable fsync/power-loss recovery, backups and automatic repair are not implemented. Godot 4.7 rendererless tests include injected rename failure, corrupt/future save protection and existing battle/progression coverage. A graphical 4.7/CachyOS review remains outstanding.

### Progress update: connected living-world first pass

Two separate original landscape candidates now replace the old portrait backgrounds in the PC hub; the old files remain intact. The second candidate's duplicate moon was removed. A transparent leading-edge ramp and a 120-pixel overlap soften the transition, but the independent landscapes do not constitute a verified seamless world; their river and mountain geometry need graphical inspection. Separate transparent clouds, light rays and localized warm light are drawn within the world view. C++ GDExtension supplies the bounded ambient motion; reduced motion holds it still. No lightning, animated water or actual 3D lighting was added. Headless Godot 4.7 import and all six smoke suites passed; real rendering, user approval and seam/visual refinement remain required.

### Progress update: world seam diagnostic and native embers

A corrected temporary static midpoint reconstruction of the two overlapping page crops shows no obvious white stripe, but their river/mountain geometry is only approximately connected. This is not a Godot-rendered screenshot or proof of seamless animation; a first diagnostic flattened transparency to white and was discarded. The originals remain separate. Added bounded C++-driven warm drifting glows using the existing transparent radial mask; they disappear under reduced motion. Godot 4.7 headless tests cover both swipe directions, geometric coverage throughout the pan, and bounded/reduced native atmosphere. Real graphical review, handcrafted seam refinement, moving water and 3D/light rendering remain open.

### Progress update: water highlights and renderer investigation

Added small river highlights on each of the two candidate backgrounds, with image-space anchors that follow the pages during swipes and C++-driven low-intensity drift. Reduced motion is stationary. This is an initial glint effect, not actual flowing-water deformation or a validated visual result. Positions were inspected in static diagnostics; no debug markers are included in the game. Six Godot 4.7 headless smoke suites and the standalone C++ test passed. The environment still lacks a graphical display server and a working Godot graphics backend, so a genuine rendered playthrough and seam/light review remain blocked here.

### Progress update: individual lights and layered clouds

Replaced three broad synchronized settlement glows with nine smaller artwork-anchored lights across both hub pages. C++ supplies individual, gentle brightness curves; reduced motion makes them constant. Added a faint second cloud bank with a different motion phase. These are alpha overlays, not physically simulated illumination, and require graphical review for alignment and density. Godot 4.7 headless tests now cover individual light bounds and position during swipes; all six suites and the C++ core test passed. No new assets were generated in this pass.

### Save transactions and victory retries

Lineup edits (including order), equipment, upgrades, reduced-motion settings and victory progress roll back in memory if saving fails. A failed victory remains pending and may be retried without double payment; desktop asks before discarding it, while the experimental phone screen prevents leaving via back or Escape until it is saved. Pending rewards are held in memory only and are lost if the game exits before a successful save. Smoke tests inject a failed save replacement and exercise rollback, retry, duplicate claim prevention and navigation. The test harness now tracks failures rather than allowing a later success exit to hide them. This does not provide fsync, concurrent-writer safety, recovery of a corrupt save, or crash-proof pending rewards.

### Campaign extension and battle onboarding

Expanded the original sequential campaign to six playable encounters, paginated on desktop and the experimental phone screen. Added stage-specific later elemental lineups, reward and enemy information, and an in-battle desktop field guide. A fresh-save headless test clears all six using a specific ranged-first lineup, twelve replays of the first stage and earned artifact upgrades. This is one route, not evidence that the balance is enjoyable or accessible to all lineups. The broader planned game, human playtesting, visual review, full battlefield, audio and unfinished destinations remain open.

### Living background on both interfaces

The phone hub now shares the desktop's living atmosphere: two independently drifting mist planes and moonlight rays drawn over its two separate 720×1280 pages, plus a warm breathing glow behind every place marker, all driven by the same native `DeckAtmosphereEffect` with a static fallback and reduced-motion freeze. While wiring this in, the desktop child class was found to redeclare four members that now live in the shared hub parent; the duplicates were removed so `desktop.gd` parses again. Headless tests cover atmosphere loading, time-driven motion, independent place flicker and reduced-motion stillness; eight Godot 4.7 suites and a headless launch pass. Rendered appearance and performance on a real phone remain unverified.

### Deck/Summon/Market build pass (PC)

Implemented the connected acquisition loop on the desktop build, per `DECK_SUMMON_SHOP_DESIGN.md`: save v4 with validated ownership and summon receipts; the Ashen Rite (weighted pool, disclosed odds, ten-guarantee, dupe refunds, commit-before-reveal with skippable staggered presentation, receipt history); the Market with three once-only relics under the same rollback transaction; a rebuilt Deck screen (filters, 12-card pagination over portrait rarity frames, detail panel with base/modified strength and equipment, lineup arrows, sealed cards that route to the rite); six-item bottom navigation with keys 1–6; generated original assets (altar chamber, rune circle, slate table, three relic icons, ring/spark/shaft FX with procedural alpha, button surfaces in use); and the first in-game 3D layer — a runtime-built primitive gate rendered through a SubViewport behind the circle. Three new smoke suites (summon transaction, shop transaction, summon UI) bring the suite to eleven, all passing headless on Godot 4.7. Nothing here has been visually reviewed: layout, art fit, 3D framing, animation timing and balance all remain unverified, and the phone screens were intentionally left on the old four-item world during this pass.

### Battle Formation & Hero Arts pass (PC)

Rebuilt the battle screen from a two-card prototype into a formation view, per GAME_RULES §31: hero chips for both commanders, front units plus two visible rarity-tinted reserve minis per side, four 100-wide action buttons (Attack/Guard/Swap/Rally with keys Space/G/S/R and the generated banner icon), a merged single field-guide line, and a reserve picker overlay that lets Swap deploy any of the three nearest reserves instead of forcing the next one. Added the player hero art RALLY (+3 Strength to the front, 4-turn cooldown, original provisional values) with log/FX coverage, and a rules-driven presentation layer: battle emits seq-stamped FX events (damage, retaliation, DoT, status, buff) that the desktop renders as rising/fading floating numbers, slash arcs (`fx-slash.png`) and status words over the struck side, static under reduced motion. Added star ratings: survivors ≥6/≥3 → 3/2 stars, first-clear bonus 10×(stars−1), per-stage best stars persisted in the save, shown on campaign cards and in the victory label; the reward claim now passes the survivor count. Visual pass: generated ruined-causeway backdrop, keyed rally icon, procedural slash, plus a second live 3D SubViewport band (AABB-normalized original GLB pedestal with fallback, emissive teal/ember torus rings, obelisks, ground disc, camera and cool/warm lighting) behind the field with moonlight shaft and sampled lantern glows. battle_smoke, desktop_smoke, progression and reward_transaction suites extended; all eleven suites pass headless on Godot 4.7 with a clean launch and `git diff --check`. Nothing has been seen rendered — 3D framing, backdrop fit, picker layout and float timing remain unverified; enemy hero arts, lane movement and sound are not implemented.

### Archived pre-2D 3D implementation: Summon Portal & Reveal Cinematic pass (PC)

**Historical implementation note:** the GLB/camera/shader/light/CPUParticles stack below was retired by the later 2D replacement. None of those 3D portal nodes are built by the current runtime, and this entry's smoke/capture claims do not validate the active Sprite2D composition.

Turned the summon rite into a full portal presentation without touching its transaction or test-visible state machine: authored an original GLB portal arch (plinth, pillars, nine voussoirs, rune keystone, emissive trim — built with trimesh, AABB-normalized in-engine with a primitive fallback), added a shader-driven vortex disc (`shaders/portal_vortex.gdshader`, progress-uniform swirl that gold-shifts and accelerates through the channel), phase-driven camera dolly (z 6.4→5.1), teal→gold OmniLight ramp (2.2→8.8 energy) and CPUParticles rune motes whose speed follows the phase (all frozen under reduced motion). The reveal now plays a cinematic: a generated shockwave ring + gold bloom from the ritual center (0.55 s), staggered card fly-ins from the portal to each grid slot (0.45 s ease-out with scale and tilt, stamped per index, instant under skip/reduced motion) and rarity-colored light columns (`fx-beam.png`, taller for rare+) with epic/legendary burst rings. Chamber gained drifting 2D rune dust; screen transitions became gold-edged panel sweeps with a seam flash (same timing/state machine). Generated `fx-shockwave.png`, `fx-rune-mote.png`, `fx-beam.png` (all visually verified) and the GLB. summon_ui_smoke extended with portal-structure, dolly, light-ramp, vortex-time, shock, arrival and reduced-motion-freeze assertions; a ten-pull probe confirmed staggered fly-ins with zero script errors. All eleven suites pass headless on Godot 4.7; launch and `git diff --check` clean. Nothing rendered visually — arch framing, shader look and motion feel remain unverified.

### Results Procession & Town Hall pass (PC)

Closed the two biggest presentation gaps in the loop: the reward payoff and the dead-end world place. Added a full-screen results overlay that opens only when a victory claim is settled (failed saves keep the inline retry flow): stage banner, three stars slamming in sequence with ease-out-back scale and generated `fx-star-rays` bursts, coin count-up to the paid reward, survivor pips and continue-to-campaign; defeat gets its own panel. Rebuilt TOWN HALL from a "not implemented" placeholder into a real screen: generated great-hall backdrop, a rotating original GLB records medallion (trimesh-authored star trophy on a pedestal, warm/cool gallery lighting in a SubViewport) with five live save-backed stats, and four service cards routing to Campaign/Artifacts/Market/Summon (`_town_services()` shared by draw and hit-test). The Artifacts screen gained a generated vault backdrop. Fixed a latent `battle.stars_for` bug (the helper lives on game_state) that the new overlay exposed. Tests: reward_transaction now asserts the procession opens, the timer advances and continue returns to campaign; desktop_smoke asserts the town viewport/camera, stats helper, interactivity and war-table routing. All eleven suites pass headless on Godot 4.7; launch rc=0; diff-check clean; draw probes (victory slam, defeat panel, town spin, vault) run with zero script errors. Nothing rendered visually — framing and feel remain unverified; the phone interface gets neither overlay nor town.

### Arena Circuit & Market Showcase pass (PC)

Turned the ARENA dead end into a full exhibition screen and gave the Market a showcase pass, in the same reason → code + generated assets → tests → docs method. Added `game_state.ARENA_BOUTS` (three fixed bouts: 30/60/100 purses, +0/+2/+4 rivals "Scrapyard Lead"/"Iron Marshal"/"The Uncrowned") and transactional `award_coins(amount)` (balance mutates, `save()` runs, failure rolls back). `battle.start_arena(state, tier)` builds eight "Circuit Fighter" units from the base strength line + bout modifier with tier-gated fire/frost and scales rival rarity; it refuses unknown tiers. Desktop: arena page (generated sand-ring backdrop with lantern warmth, rotating original `arena-totem.glb` trophy in a 470x400 SubViewport under warm/cool/ember light, three bout rows with ENTER buttons, hover lift), arena-aware battle header/result label/results overlay ("BOUT WON/LOST", `fx-coins` burst behind the purse count-up, RETURN TO ARENA), arena-first claim branch in `_claim_battle_reward` (pays purse via `award_coins`, never `mark_stage_won`), `battle_arena_tier` flag set on entry and cleared by campaign starts, and arena-aware ESC/continue routing. Market: generated `shop-front-source.png` backdrop (hit rects untouched), three 240² pedestal showcases (shared pedestal GLB + billboarded relic icon quad + warm/cool lights, spin/bob frozen under reduced motion) drawn into the existing icon rects, card drop shadows, and a 0.9 s purchase celebration (`shop_fx_index/shop_fx_t`: shockwave ring + three rising `fx-coins` + card flash). Generated `arena-source.png`, `shop-front-source.png`, `fx-coins.png` (single-canvas keying) and `arena-totem.glb` (trimesh, 11 meshes). New 12th suite `arena_flow_smoke.gd`: award_coins success/≤0-reject/failing-save rollback, start_arena tier construction (strengths, elements, heroes, refusal), enter → pending-retry victory claim (purse paid, completed/stars untouched) → Continue → arena, defeat pays nothing, campaign battle clears the flag, three showcases built, purchase spends coins and drives the FX to retirement. All twelve suites pass headless on Godot 4.7; `git diff --check` clean. Nothing rendered visually — totem/showcase framing and FX feel remain unverified; no bout history or repeat reward; the phone interface has no arena screen.


### Interface Design System & Reference Review pass (PC)

Answered the real-renderer feedback that screens read as "one illustration with flat boxes": initialized the `game-ref` submodule (read-only study under the RESEARCH_LOG ground rules), re-read the visual-interface research and the user's own concept sheets, and built an original interface kit — nine-slice ink-navy/gold plates (`plate-9`, `gilt-9`, `inset-9`, `chip-9`), screen vignette, header ornament rule, woven card face, three radial glow pools, and a fully regenerated navy+gold button set (the diagonal artifact is gone). Code: `_nine_slice`/`_plate`/`_screen_veil`/`_draw_atmosphere` helpers in hub.gd, `_draw_box` auto-upgrading large surfaces to textured plates, nine-sliced buttons with contrast-correct labels, ornament rules under section headers, pulsing violet glow on the active nav item, drop shadows + gold light pools on campaign/inventory/shop cards, card faces in portrait wells, a gilt frame on the results overlay, a display-only **Relic Ledger** filling the artifacts screen's empty right half, and drifting warm dust motes with vignette applied between page content and navigation (frozen under reduced motion). Fixed the cross-wired arena/shop backdrops (verified by pixel statistics after image display proved unreliable), restyled the then-active 3D Summon arch to dark basalt with a pulled-back camera (historical; the 3D gate has since been retired), and stopped drawing the portrait-era concept band with foreign labels on PC — the page band now uses our own wilds art. All twelve suites must stay green headless; every hit rect is unchanged; nothing has been seen rendered.


### Ambience pass (moving backgrounds, FX, light)

Folded in the user's second reference set as a motion directive: every page backdrop now breathes with a slow pan, two fog bands drift across the plate (new `fx-mist-strip.png`), the moonlight shaft sways and pulses, flank torch pools flicker on multiplied sines, the battle causeway gains mist under its cards, and ten warm embers rise and fade over every screen — all from one `_ambience_time()` gate that freezes the whole layer to a static pose under reduced motion. Hit rects untouched; documented in GAME_RULES §36.


### Presentation FX layer pass (VFX, shaders, native motion)

Answered the "add effects, VFX, light, moving things — write GDScript, shaders and C/C++" directive with a rules-free presentation layer: a pooled `fx_director.gd` (bursts, coin flights, floating text, glows, dissolves, sheen/shimmer overlays, screen shake), four new canvas shaders (card dissolve with burning edge, button sheen, rarity shimmer, glow pulse) driven by a C++-generated noise texture, and two new pure C++17 motion cores (`arc_motion`, `shake_field`) exposed through the existing GDExtension as `DeckArcMotion`/`DeckShakeField` with standalone + smoke tests and a GDScript fallback. Battle events now carry presentation metadata (ranged/element/guard/fall) that spawn projectiles, impacts, status tags, shield hexes and frame dissolves; results gain an opening reward chest, arena medal stamp and coin showers; the then-3D Summon gate gained an emissive core-orb GLB (historical; the current Sprite2D gate does not load it); the arena viewport a lit prize-chest GLB; buttons gained pressed art and a sheen sweep; the deck shimmers on hovered epic/legendary frames; low strength closes a danger vignette; the header purse rolls instead of snapping. All assets are generated by committed tools (`tools/gen_pass7_fx.py`, `tools/gen_glb_models.py`, `tools/native/fx_noise_gen.cpp`) and alpha-probed. Reduced motion resolves flights instantly, freezes shader time and never shakes. Documented in GAME_RULES §37.


### Battle attack choreography and status presentation pass

Studied the reference's attack presentation surface (`IBattleWindowAnimation`,
`IConfigFightAnimationData`, `ParticleArrowType`/`Arrows.glb`, `CardFX.glb`,
`BattleCardUIFX` turn counters, the three damage-bubble flavours) and shipped the
original Deck of Doom equivalent: melee cards lunge 120 px toward their target with
ease-out/ease-in recovery while impacts land at the hit moment; ranged strikes fly five
new element-specific projectile sprites on per-element flight profiles (fire lobs and
spins, lightning is fast and flashes, frost/poison ride flat waves); struck cards shake,
tint and wear a pulsing target frame; statuses wash the art, sweep in, pop their icon on
every per-turn `decay` event and dissolve out on `break`; guarded hits float a teal
`−N GUARDED` bubble; floater numbers pop like the reference scale tween. Fixed the latent
pass-7 sequence-reuse issue so every fresh battle repaints its first events. Reduced
motion keeps washes/counts/numbers and drops all travel. Documented in GAME_RULES §38.

### Deck builder interface, directional navigation and motion pass

Studied the `oil-ui` motion corpus (three motions per screen, one moving slab,
directional page travel with exit ≈60–70 % of enter, card tilt + pointer sheen, one
ambient per screen, reduced = instant) and Black Deck RE's deck builder declaration
(`DeckPanel` hero+8 hierarchy, `CardType`/`AttackType` filters, dual-capacity
collection) — evidence in `reference-research/OIL_UI_DESIGN_STUDY.md` and
`reference-research/DECK_BUILDER_LAYOUT_STUDY.md`. Shipped: a big generated hero
portrait panel with Rally ability plate, a 4×2 battle-order lineup grid with per-card
reorder arrows, kind + attack filter rows underneath, a hero-first paginated collection
strip with `LINEUP/SEALED` capacity, a directional gold-edged wipe whose backdrop
(`bg_pan`) travels with the swipe so screens feel connected, a single sliding nav slab
with icon pop, first-entry stagger and pointer tilt/gloss on cards, plus a new C++
spring core (`DeckSpringMotion`) driving the slab and pan. Reduced motion parks all of
it. Documented in GAME_RULES §39.


### Historical Summon portal 2D replacement (separate-art step; superseded)

The first 2D replacement retired the 3D scene and used a lazy transparent 520 × 520
SubViewport with four rarity-mapped doorway illustrations, a Sprite2D contact shadow,
an aura, three textured orbit sprites, and a bounded 24-sprite mote pool. It kept the
shared page-viewport manager and left Battle/Town/Arena/Market viewport paths intact;
transaction timing, rates, labels, guarantees, costs, pools, and receipts were unchanged.
That separate doorway/chamber composition is historical and is not the active Summon
renderer. The old portal GLBs, generator scripts, contact-shadow mask, and spatial shader
remain archived rather than runtime dependencies.

The earlier 1600 × 900 normal full-suite capture at
`/tmp/deck-of-doom-current/full-1600-normal-current-source-2026-12-15/` contains 57 frames;
its Summon images predate the integrated plates and are superseded. The six-state normal
and reduced integrated-plate captures under
`/tmp/deck-of-doom-summon-integrated-20261215/{normal,reduced}/` are a later pre-bloom
snapshot, retained for provenance only.

### Current integrated-plate Summon and additive-bloom follow-up (25 December 2026)

The current renderer selects one of four approved 1376 × 768 rarity plates, each with its
own gateway, and uses `summon_aperture.gdshader` to sample only that plate's source-space
opening. It does not draw a second gate. The existing 520 × 520 transparent 2D effects
viewport has one tier-tinted additive `Sprite2D` bloom using `world/light-glow-alpha.png`;
its scale is clamped to 2.0–2.9 and alpha to 0.06–0.16. This is local 2D additive
compositing, not HDR/post-process glow or a physical light. Reduced motion keeps the bloom,
aperture shader, and choreography static. The layout, hit geometry, game rules, receipt,
and transaction flow are unchanged.

On 25 December 2026, `tests/summon_ui_smoke.gd` and `tests/desktop_smoke.gd` passed after
the bloom change; the latter retains its known headless Market pixel-signature skip because
`frame_post_draw` is unavailable. `tests/screenshot_probe.gd --suite summon` produced six
normal and six reduced frames at 1600 × 900 under
`/tmp/deck-of-doom-summon-bloom-20261215/{normal,reduced}/`, with zero harness failures.
The `20261215` directory suffix is a retained label, not the capture date.
The capture snapshot digest is `ffc295ccde0e57c1d0b2c1805b69a8f260ff15fb6981608a26934595eb8ea2f3`
(commit field `ad50158-dirty`); the renderer is Godot 4.7 Forward+ Vulkan on SwiftShader
CPU, not a physical GPU. The four idle tiers in both runs have been displayed and inspected,
but explicit visual sign-off remains pending. This is not 1920 × 1080, interactive-desktop,
target-renderer, or low-end-device acceptance. The startup probe targets the integrated
Verdant plate; the latest one-run headless observation is recorded in
`docs/PERFORMANCE_BASELINE.md` and is not a controlled benchmark. No low-end Android/60 FPS
measurement has been completed.
