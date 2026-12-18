# Deck of Doom — production roadmap

## Mission and non-negotiable direction

Make an original, complete and maintainable fantasy card-battle game, first for PC/Linux (including CachyOS) at a 1920×1080 design size, then adapt it to phones. The reference is a research source, not an instruction to copy art, audio, code, exact layout or unsupported rules. GDScript owns game logic; use Godot effects/shaders and optional C/C++ when justified, not a native UI replacement. Target Godot 4.7 and validate on that version.

The user wants the atmosphere and richness of the reference while retaining original assets and a polished interface. Use bottom navigation—not a left rail. For now, do not generate or display hero or unit portraits: use empty frames. Preserve `assets/backgrounds/main-left.png` and `main-right.png` as two separate files. Keep and consult the eight user screenshots in `reference/` and the approved battle concept; do not claim the current interface has been accepted.

## What 'playable' means

A player can start the game, understand navigation, assemble a legal deck from an owned collection, choose an unlocked campaign encounter, play a battle with meaningful decisions, see a clear outcome, claim rewards once, improve their collection and continue or replay. Closing and reopening preserves their progress. The entire loop is coherent and testable in an actual graphical build—not just a collection of disconnected screens, automated battles or a headless test.

This is the **first complete playable milestone**, not a claim the final game or all long-term systems are finished. Later work expands depth, content, accessibility and polish.

## Current baseline and honest gaps

- The project already contains desktop/hub, simple battle, progression code and earlier tests. It is not a complete game. The active desktop currently draws a left rail and displays portraits contrary to the present direction. Some named destinations are unimplemented.
- Existing battle has one active card and automatic alternating actions. The first meaningful battle milestone must add actual decisions and a clear board; it must not be represented as already complete.
- Existing save data and equipment behavior need migration planning. In particular, do not collapse multiple legacy items associated with a character when introducing item instances.
- The project currently declares Godot 4.2 features; earlier tests used a custom headless 4.2.2 build without a renderer. They do not establish compatibility, appearance or sound on Godot 4.7.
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

**Implementation:** replace the desktop left rail with a bottom bar. Make the world legible and alive with subtle fog and environmental motion, subject to reduced-motion settings. Establish one route owner and explicit screen/back behavior. Keep current save data intact and ensure unavailable destinations say so clearly rather than pretending they work. Empty framed areas replace all currently displayed hero/unit portraits.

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
