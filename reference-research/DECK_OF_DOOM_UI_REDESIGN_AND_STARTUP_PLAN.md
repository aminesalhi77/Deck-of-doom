# Deck of Doom — UI redesign and startup investigation plan

**Remaining-work checklist:** see [`UI_REDESIGN_REMAINING_WORK_PLAN.md`](UI_REDESIGN_REMAINING_WORK_PLAN.md) for the current per-screen plan, rationale, asset gates, and acceptance criteria.

**Status:** phase-by-phase implementation in progress. Phase 0 (reference/behavior audit) is complete; Phase 1 (shared visual and startup foundation) is implemented with static checks; Phase 2 (screen-specific art/layout) includes the dedicated, lazily loaded deck-archive backdrop; Phase 3 behavior (inventory, market, town, sparring) is source-validated. The reference-targeted pass includes keyed buttons/panels and a sparring stand; dedicated inventory/market/sparring/summon environments; a live-data summon altar and odds window; ten selected-biome campaign plates; and shared ornamental buttons, panels and window chrome. A source-level four-profile summon portal pass is now present (tiered ring geometry, anchor motifs, shader patterns, particle palettes and layered lighting); `gdparse` and `git diff --check` pass for the latest edits. No composed-screen renderer review or Godot smoke run has been performed, so neither the whole UI nor the portal is claimed to match the references yet. The 13 owner-supplied screenshots remain visual references, not game data or production art; see [`ui-redesign-references/README.md`](ui-redesign-references/README.md).

**Runtime status (updated 2026-12-15):** the owner lifted the earlier no-Godot restriction for P0 work. An attempt to download the official Godot 4.7 binary through GitHub and the GitHub API was blocked when both redirected to `release-assets.githubusercontent.com`, outside this sandbox's outbound-host allowlist. No Godot executable is installed; this environment has no display, Xvfb, `/dev/dri`, or discoverable GL/EGL libraries. Runtime tests, rendered captures, and timings therefore remain pending; the owner later waived P0's render gate, which is not visual acceptance. Static counts or file sizes must not be presented as performance gains.

## 1. Goals and boundaries

Deliver a cohesive, implemented redesign of the existing 1920 × 1080 desktop game. Preserve the local campaign, deck, inventory, summon, sparring, market, battle and save rules; update presentation and screen composition without inventing new economy values or silently changing gameplay. Use original repository assets and newly authored UI components. Do not package the screenshot references as game art or copy art from the separate reference repository.

Visual pillars:

- Illustrated dark-fantasy environments remain visible around the playable content.
- Deep navy/charcoal glass-and-steel surfaces, aged brass frames and controls, ivory serif display typography, restrained teal and rarity colors.
- A consistent top identity/resource strip and bottom navigation across destinations.
- Clear hierarchy: one selected/focal item, concise live state, useful secondary information, then actions.
- Reusable resource pills, section headers, inset panels, rarity frames, buttons, progress tracks, and modal chrome rather than screen-specific one-off styling.
- Hover, selection, unavailable, disabled and keyboard-hint states must remain distinguishable without animation or color alone. Preserve the current reduced-motion path.

### Phase tracker

| Phase | Status | Exit criteria |
|---|---|---|
| 0 — Baseline and guardrails | Complete (source/static audit) | References mapped, interaction/economy/save boundaries identified, reference directory kept out of runtime imports. |
| 1 — Shared chrome and startup path | Implemented; static checks only | Shared resource chip/sigils, lazy portrait/relic loader, deferred page viewports; no `game_state.gd` rule changes. |
| 2 — Deck builder and collection | Implemented; static validation passed, renderer review pending | Original deck-room backdrop integrated as an async first-draw resource; card layout/hit geometry unchanged; lazy-load fallback/cache smoke assertions added. |
| 3 — Inventory, market, town and sparring | Behavior source-validated; initial reference-art integration added; static parsing/diff checks pass; smoke assertions unrun and renderer review pending | Persistent collection ledger and rarity/set summaries; rarity-ordered market with explicit affordability; faction progress with CTA-aligned input; six drill stands with distinct locked / empty / drilling / ready states and a paged all-owned-unit picker. Purchase, upgrade, unlock, training, and timer rules remain in `game_state.gd`. |
| 4 — World, campaign and arena | Implemented in part; needs static audit | Keep route IDs and navigation contracts stable; align map, page chrome and secondary destinations. |
| 5 — Summon, battle and results | Presentation work in place; needs static audit | Preserve live rates/receipts/combat events; check effect hierarchy and reduced-motion behavior in code. |
| 6 — Accessibility and performance evidence | Runtime authorized but unavailable in this sandbox | No Godot executable or renderer could be provisioned; no measured startup/first-use claim without actual timings. |

## 2. Existing screens and implementation anchors

The configured entry is `scenes/desktop.tscn` → `scripts/desktop.gd` → shared state helpers in `scripts/hub.gd`; coordinates use a 1920 × 1080 design canvas. `desktop.gd` already has a substantial component vocabulary and working interactions, so redesign should deepen/reuse it, not replace functional transactions with screenshot mockups.

| Reference area | Current implementation anchor | Redesign target |
|---|---|---|
| Main / world hub | `_draw_desktop_header`, `_draw_desktop_world`, `_draw_desktop_navigation` | Illustrated place map, clear campaign objective, visible three-resource ledger, persistent bottom nav and compact overflow/settings. |
| Campaign biome overview and selected route | `_draw_desktop_campaign`, campaign hit geometry/zoom helpers | Keep map-led overview and connected node route; strengthen breadcrumb, progress, selected-node panel and readable primary battle action. Preserve stable node IDs and route rules. |
| Deck builder and card inspection | `_draw_desktop_deck`, `_draw_deck_detail`, `_draw_card_info_window` | Hero lead panel, eight-card lineup, readable filters and collection; rarity-framed inspection with equipment/skill/stats. Preserve lineup and detail-button behavior. |
| Four summon tiers | `_draw_desktop_summon`, `_draw_summon_banner`, `_draw_summon_ritual`, `_draw_summon_overlay` | Reusable Verdant/Azure/Violet/Rainbow altar identities and strong tier changes. Keep rates, pity, token costs, saved receipt and reveal sequencing in `game_state.gd` untouched. |
| Artifact collection | `_draw_desktop_inventory` | Selected-card rail, owned/equipped states, artifact grid, set progress, cost, and a clear collection ledger. |
| Sparring picker and training | `_draw_desktop_sparring`, `_draw_sparring_picker`, `_draw_sparring_info` | Six readable drill stands, visible timer/ready state, explicit unit-choice modal and unlock costs. Keep training transactions unchanged. |
| Market | `_draw_desktop_shop`, `_draw_market_crates` | Relic/token tabs, rarity-led merchandise, one clear purchase action, price/owned state and paging. Keep local purchase rules. |
| Battle and results | `_draw_desktop_battle`, `_draw_results_overlay` | Preserve card legibility and target feedback; keep result rewards, combat state and event processing authoritative in their models. |

The Gemini altar notes are an FX reference only. Existing banner rules and per-banner pity are authoritative. The opening intro and More menu have code-level smoke coverage; the baseline intro was 13.4 seconds and now targets 6.3 seconds. That affects perceived time-to-play, not engine startup, and remains unverified in a running renderer.

## 3. Staged implementation

### Pass A — shared visual language and asset hygiene

1. Keep the supplied references under `reference-research/ui-redesign-references/`; ensure the research directory remains excluded from Godot runtime imports.
2. Establish shared page-header, resource-pill, panel, button and selection-state primitives using the current 9-slice UI kit and a small owner-authored vector resource chip. Preserve button rects and hit testing while restyling.
3. Apply the shared chrome to the world and screen headers; keep the top strip concise and the five-item navigation anchored at the bottom.
4. Replace eager preload maps for the full unit portrait and relic-icon collections with requested/cached textures. Show existing neutral fallback art until an async request finishes; redraw when it is ready.
5. Stop constructing every page’s 3D SubViewport in `_ready()`. Create each viewport only on first visit, disable it while its screen is inactive, and keep animated updates limited to the active screen. Keep the shop’s small number of 3D showcases bounded; use static original icons elsewhere.

### Pass B — screen-by-screen composition

1. World: make the illustrated map and campaign path the visual focal point; retain the secondary destinations and existing world-page interaction.
2. Campaign: clarify where the player is, what is selected, completion progress and the next valid action without changing route data or zoom/hit geometry.
3. Deck and card detail: preserve the current 1 hero + 8 unit layout and filters; improve separation of identity, combat value, skills and equipment. The new low-contrast archive backdrop is requested asynchronously on first deck draw and keeps the world art as a safe fallback.
4. Summon: visually distinguish the four banners using their existing colors and altar effects; expose live odds/pity/cost clearly; never move the transaction out of `game_state.gd`.
5. Artifacts and market: improve selected-card context, rarity, set completion, affordability and owned/unequipped states; retain existing prices and save-backed actions.
6. Sparring: keep locked, empty, drilling and ready states visually distinct; improve unit selection and timer emphasis while preserving the six-slot rules.
7. Battle/results: keep action targets unobscured; retain event-driven effects, deterministic state and reduced-motion behavior.

### Phase 3 implementation notes

- Inventory now shows four owned relics per page beside a persistent ledger, so the collection overview no longer disappears on larger saves. The ledger reports recovered count, rarity distribution, and the selected card's active set progress, normalized to each set's actual catalog size; equip/upgrade hit targets match their visible controls.
- Market merchandise is ordered by the existing rarity ladder and name. Offer buttons reflect owned / buy / need-coins states, and the footer summarizes the live rarity mix. The market still calls the existing `purchase_artifact` and `buy_token_pack` transactions.
- Town faction cards show level-to-cap progress and the next Strength increment. Only the explicit coin action is interactive; `level_faction` remains authoritative.
- Sparring slots make locked / empty / drilling / claim-ready states more distinct. The chooser pages through the full owned roster, labels unavailable units already in training, and supports Escape. Slot unlock costs, drill duration, claim timing, and Strength gains remain unchanged.
- `tests/desktop_smoke.gd` and `tests/summon_ui_smoke.gd` were updated with ledger and CTA hit-target checks, token-pack affordability, picker paging/Escape/full-roster checks, rarity/name ordering, offer-state, and purchase assertions. They were parsed statically but **not run** during the earlier no-Godot phase. The owner has since lifted that restriction, but the runtime/renderer could not be provisioned in this sandbox; the smoke and visual results remain pending.
- `gdlint` remains non-clean across the three touched desktop/UI scripts (523 findings versus 539 on their `HEAD` versions); the Phase 3 added/modified ranges had no lint findings after review. Do not describe the overall lint result as clean.

### Pass C — motion, accessibility and consistency

- Use the same panel/button/selection primitives for all pages and modals.
- Keep hover animation subtle; keep reduced-motion states still and fully informative.
- Preserve text equivalents for rarity, timers, resource costs, status and selection. Avoid flashing/large full-screen effects as the only indication of an event.
- Keep input rectangles aligned with the visible controls. Existing smoke tests cover interaction contracts; add tests for any changed shared geometry and lazy-resource behavior.

### Reference-targeted art integration (initial pass; renderer pending)

- `image-20.png` now has a dedicated archive background with a high skylight and dark lower aisle, plus keyed ornate panels behind artifact cards and the collection ledger. Larger equip/upgrade actions use the new button faces. Artifact names, rarity, bonuses, set progress, prices and enabled states continue to draw from live game data.
- `image-21.png` uses the fortress-yard background shared with training and an ornate unit-picker shell; picker rows, busy labels, paging and the close action remain dynamic.
- `image-22.png` uses a dusk castle-yard background, the panel kit for training slots and a transparent wooden sparring-stand illustration beside slot content. Lock, empty, drilling, ready, costs, timers, portraits and actions remain code-driven.
- `image-23.png` now has a dedicated lantern-lit market-hall background and the same panel kit for rarity-coded offers; item icons, rarity, prices, owned/affordable state, purchase action and pagination remain live data.
- These environments are standalone 1376×768 RGB paintings; they are drawn once (not tiled) so arches, towers and the market hall do not repeat across the viewport. `tools/process_ornate_ui_assets.py` continues to key and size only the magenta-backed foreground assets. Checkerboard drafts remain reference-only and are not preloaded.
- The individual images were inspected, but the composed screens have not been reviewed in Godot; no layout is represented as a verified visual match.

### Summon-tier reference art (current batch)

- Four source-only room paintings were generated for Verdant, Azure, Violet and Rainbow, after visually checking all four summon references. They retain the same dark-fantasy stone architecture while changing the tier's environmental read (living green ruins, glacial arches, amethyst crypt, and celestial star hall); there are no baked labels, costs, pity values, or controls.
- `tools/process_summon_backdrops.py` produces distinct opaque 1920×1080 RGB runtime plates from those drafts using a centered 16:9 crop, LANCZOS resampling and restrained sharpening. The source drafts remain in `reference-research/ui-redesign-references/` and are not loaded by the game.
- `scripts/desktop.gd` selects a plate by the authoritative `summon_banner` ID and requests it through the existing async texture loader; the legacy chamber remains the visible fallback while the request resolves. `SUMMON_PORTAL_PROFILES` now also tunes each banner's shared GLB arch/core assembly: four orbit-ring arrangements, four anchor mesh motifs, vortex speed/twist/rune frequency, mote and spark profiles, camera offsets, and one key plus two rim lights. The canvas adds each tier's own orbital/rune signature. `game_state.gd` banner definitions, costs, odds, pity, guarantees, receipts, and reveal behavior are untouched. This is static implementation only; all composed renders remain unreviewed.
- All four source drafts and processed outputs were inspected as individual images. The summon-screen layout and final layered composition have not been reviewed in-engine; do not claim a verified match. The owner later authorized Godot/runtime validation, but the required executable and renderer are unavailable in this sandbox.

### Shared chrome and campaign-route follow-up (static only)

- Full-size desktop actions now use the shared navy/brass primary and secondary button faces instead of restricting the ornamental style to inventory, market and sparring. Compact icon/filter controls retain the small legacy face so their labels and hit targets stay legible.
- Major panels use an adaptive nine-sliced ornamental surface; `_draw_window_chrome` applies the same panel skin plus a title bar, framed border and textured close affordance to dialogs. Header/resource pills, tabs, navigation, page cards and modal panels share the same dark navy, brass, ivory and teal vocabulary.
- The summon page is composed around four compact, live-data tier tabs, the altar, two featured-unit previews, a pity dial and pull actions. A dedicated modal reveals live rarity weights and pools. Banner IDs, pity, odds, token costs, receipt persistence and result sequencing remain unchanged; Escape and close/outside-click dismiss the odds window.
- Ten campaign environment plates were processed and visually mapped with the labeled `campaign-route-contact-sheet.png`. The selected biome's plate is requested asynchronously after the overview zoom; node coordinates, state, text, rewards and input remain code-driven. Source-to-filename mapping is confirmed, while route composition and all other screens still need renderer review.
- Static GDScript parsing and diff checks are the only validation completed so far. Runtime validation is now authorized but remains pending because the official binary download is blocked by the sandbox host allowlist and no display/graphics backend is available.

### Pass D — static verification and performance evidence

1. Run static GDScript parsing, targeted formatting/lint checks, SVG validation, path/reference checks and `git diff --check`.
2. The owner lifted the earlier no-Godot instruction on 2026-12-15. Godot 4.7 binary acquisition was attempted, but GitHub release downloads redirect to a host blocked by the sandbox; the environment also lacks a display/graphics backend. Smoke tests, a real 1920 × 1080 renderer pass, and runtime screenshots remain pending for infrastructure reasons, not because they are out of scope.
3. Keep `tools/profile-desktop-startup.gd` as a future measurement harness: it emits startup, async deck-backdrop/portrait/relic readiness, and per-page viewport-construction samples. Its headless next-process-frame values are not GPU render timings.
4. Cold/warm launch and first-use measurements remain uncollected. Never turn preload counts, asset sizes, or static code inspection into a speedup claim.
5. While renderer access is unavailable, continue using code-level tests to preserve input rectangles, screen navigation, reduced-motion behavior, save boundaries and live game-state transactions; these checks do not substitute for P0 runtime evidence.

## 4. Startup investigation: evidence vs. hypothesis

Observed static leads:

- The root scene uses `scripts/desktop.gd`, which contains 318 direct `preload()` expressions at the study point. Two large maps contain portraits and equipment/relic icons, so those eagerly loaded maps are the primary resource-loading hypothesis.
- `assets/production/units` occupies approximately 428 MiB and `assets/production/equipment` approximately 164 MiB in the checkout. These disk totals are not the same as runtime load time or decoded GPU/RAM cost.
- `_ready()` previously created the summon gate, 2180 × 848 battle arena, town trophy, arena totem and shop showcase SubViewports immediately. Several used `UPDATE_ALWAYS` even when the related screen was not open.
- The baseline first-run opening sequence was 13.4 seconds; the desktop implementation now targets 6.3 seconds. This is a perceived-time change, not an engine-startup measurement, and has not been renderer-verified.
- The owner has since lifted the no-Godot restriction. No cold/warm timing, real renderer profile or engine smoke suite has yet been produced because the Godot 4.7 binary download was blocked and the sandbox has no display/graphics backend; these results remain pending and unmeasured.

Intended optimization order: remove full-collection portrait/relic eager loads; defer non-startup page viewports; stop inactive viewport rendering. Further streaming or timing-driven changes remain pending until a renderer-capable Godot runner can produce measured evidence. Avoid speculative deletions or a broad asset-pipeline rewrite without measurements.

## 5. Acceptance criteria

- All 13 supplied reference images remain preserved in `reference-research/ui-redesign-references/`, outside the game’s shipped/imported UI assets.
- User-facing screens use one coherent dark-fantasy visual system and existing gameplay data/actions; no reference screenshot is displayed as a screen.
- The resource header and bottom navigation remain consistent; every displayed control has matching hit geometry and a visible unavailable/disabled/selected state.
- Banner rates, pity, currency spending, purchases, lineup, training, campaign progression, battle state and save behavior are unchanged by presentation work.
- Full-roster portrait and relic textures are no longer synchronously preloaded at app start; page-only 3D viewports are not created at app start and do not render continuously while inactive.
- Startup/first-frame and first-visit measurements are either recorded with Godot 4.7 or explicitly listed as pending; static size/counts are not reported as measured speedups.
- Existing smoke tests remain valid or are intentionally updated to assert the lazy-loading contract. Godot validation is authorized but remains pending until a compatible executable and renderer are available.
