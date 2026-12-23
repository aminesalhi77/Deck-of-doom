# Deck of Doom UI Redesign — Remaining Work Plan

**Status:** P2 is **COMPLETE (user-confirmed 15 December 2026)**. P3 is **COMPLETE AND RETIRED AS ACTIVE WORK (23 December 2026)**: P3-01 implementation, behavioral checks, and in-sandbox composed review are complete in all four P3-aware size/motion suites; all 12 contact sheets covering 24 state-group composites were reviewed; the expanded reference-led audit found no additional evidence-backed asset/FX gap. The P4 behavioral regression gate is now complete: all 16 smoke scripts and both helper probes passed in a fresh run on the custom Godot 4.7 Forward+ Vulkan build using SwiftShader CPU; logs are under `/tmp/deck-of-doom-p4/smoke-logs-vulkan/`. P0 remains open and the UI is not globally visually approved: a focused 1600×900 software review found and corrected the localized `VIS-13` Summon-odds copy defect, with six-state recaptures in all four size/motion cells. Page-wide fine-copy disposition, interactive scaled-desktop review, and the renderer-sensitive `VIS-10` hardware comparison remain open. Any prior no-render administrative waiver was not visual sign-off.<br>
**Branch:** `arena/686a1a4d-deck-of-doom`<br>
**Last reconciled:** 23 December 2026 (UTC; final P3 capture/review reconciliation)<br>
**Next review checkpoint:** P0 follow-up after suitable hardware and an interactive scaled-desktop session are available (not scheduled). The 23 December 2026 checkpoint closed P3; it did not accept P0.<br>
**Purpose:** turn the unfinished reference-alignment pass into independent, reviewable workstreams with a reason, implementation steps, asset decision, and acceptance checks for each.
**P0 evidence log:** see [`UI_REDESIGN_VISUAL_ACCEPTANCE_PACKET.md`](UI_REDESIGN_VISUAL_ACCEPTANCE_PACKET.md) for capture coverage, blockers, and the current defect register.

## 1. The honest baseline

A substantial source-level pass exists: shared ornate panels/buttons and window chrome, new page environments, campaign/map work, summon tier backdrops, and several modal/interaction updates. Four summon profiles now tune a shared 3D arch/core with tier-specific ring arrangements, anchor motifs, shader patterns, particle profiles, and lighting. Static parsing and diff checks have passed for recent edits.

**That is not proof of a visual match.** A custom Godot 4.7 build and SwiftShader Vulkan path now produce composed screenshots. P3-aware full suites cover all four cells: 56 frames at 1920×1080 normal (`/tmp/deck-of-doom-p3/full-1920-normal-v1/`), 55 at 1600×900 reduced (`/tmp/deck-of-doom-p3/full-1600-reduced-v1/`), 56 at 1600×900 normal (`/tmp/deck-of-doom-p3/full-1600-normal-v1/`), and 55 at 1920×1080 reduced (`/tmp/deck-of-doom-p3/full-1920-reduced-v1/`). All report zero harness failures and input digest `e93860bb0a085320318ccebc50000421604aa570553f73c42ffc6a2defdbc6a1`. The earlier P2 baseline suites remain historical provenance; the changed P3-01 Summon states were also captured in targeted six-state runs at both baseline targets. Broad contact-sheet review covers every frame across all four current suites and found no new coarse layout/clipping blocker; this does not establish fine-copy legibility or interaction acceptance. Reduced motion begins directly at Begin, so Skip is not a reachable reduced-motion pose; normal-motion Skip is captured at both sizes. Exact paths, manifests, digests, and review dispositions are in [`UI_REDESIGN_VISUAL_ACCEPTANCE_PACKET.md`](UI_REDESIGN_VISUAL_ACCEPTANCE_PACKET.md). The renderer is software Vulkan on CPU, not an interactive desktop or target GPU; keep that limitation explicit, especially for 3D lighting. The container has no display session or `/dev/dri`, so actual scaled-desktop interaction and suitable-hardware light comparison cannot be performed here. `VIS-10` and target-GPU shadow appearance/performance remain open under P0. Runtime smoke tests establish behavior, not visual acceptance. P2 is user-confirmed complete; P3 implementation and in-sandbox validation are complete. The UI remains **globally visually unaccepted** until the remaining P0 review gates close.

### Guardrails for every workstream

- `game_state.gd`, save files, battle rules, live rates, costs, pity, rewards, and stable campaign IDs remain authoritative. A visual pass must not change them incidentally.
- Reference screenshots are visual targets, not production art, text/data sources, or permission to copy proprietary/reference assets.
- Preserve existing visible-control rectangles and their corresponding hit rectangles. Update them together only when a reviewed screen proves a layout change is necessary.
- Preserve modal priority, Escape/close behavior, keyboard paths, and reduced-motion behavior. Never make animation or color the only state cue.
- Keep `reference-research/` out of the runtime asset path. Production art stays original, text-free, and documented in `assets/production/ASSET_MANIFEST.md`.
- **Asset gate:** do not generate a replacement image just because a page is unverified. First identify a concrete gap in a composed screenshot. New image assets should solve that gap, not conceal a layout/input problem.
- **Campaign direction:** use `ui-redesign-references/image-12.png` (selected region) and `image-13.png` (world overview) as the visual targets. The owner has asked for the in-game Campaign to match those references; do not wait for the obsolete keep/revise/revert framing. Keep or revise existing route plates according to their fit, while preserving progression, stable IDs, hit geometry, and input behavior.

## 2. Visual acceptance packet (the P0 dependency)

### Why this comes first

The biggest remaining uncertainty is composition. Composed software-Vulkan screenshots now exist, so stop treating the renderer as wholly unavailable; use the reviewed captures and the exact gaps in the P0 packet. The current path is SwiftShader CPU rather than target hardware, so use it to assess layout/copy/state and qualify renderer-sensitive lighting. Inspect first; then make the smallest evidence-backed correction.

### Baseline state inventory and evidence

The reference set below defines the required page/state matrix. Current-source evidence is the four P3-aware full runs listed in the P0 packet: 56 frames each at 1920×1080 normal and 1600×900 normal, and 55 frames each at 1600×900 reduced and 1920×1080 reduced. All four report zero harness failures and share input digest `e93860bb0a085320318ccebc50000421604aa570553f73c42ffc6a2defdbc6a1`; the earlier P2-baseline suites are historical and predate P3-01. All four current runs have been broad-composition-reviewed. Fine-copy legibility, interactive scaled-desktop behavior, and suitable-hardware lighting/performance remain separate P0 gates. Capture settled frames after transitions, and use reduced-motion runs to verify static equivalents:

1. Opening/title and World hub on both map pages.
2. Campaign overview; a frontier biome; a later/locked biome; one selected route with a locked node; one event choice; one battle detail.
3. Deck builder with a full lineup, collection filters, and one card-detail modal; also show skill and relic subpanels.
4. Summon idle for **all four** banners; then the odds/pool window and a reveal. Include reduced-motion mode once.
5. Artifact collection with few and many owned relics; a card with equipped/unequipped state and set progress.
6. Market relic and token tabs, store modal, affordable and insufficient-funds states.
7. Town services, records, and factions; Arena bout selection.
8. Sparring with locked, empty, drilling, ready, and full-roster picker states.
9. Battle idle, selected attacker/target, status effects, and victory/defeat results.
10. More menu, audio settings, field guide, retreat confirmation, and other frequently used overlays.

The four requested size/motion cells now have full P3-aware composed capture coverage: 56 frames at 1920×1080 normal, 55 at 1600×900 reduced, 56 at 1600×900 normal, and 55 at 1920×1080 reduced. All four were broad-scanned by contact sheet across the opening/World, Campaign, Deck/Summon, Inventory/Market, Town/Arena/Sparring, Battle, and overlay states; no new coarse clipping/overlap blocker was identified. All 12 contact sheets covering 24 state-group composites are under `/tmp/deck-of-doom-p3/review-p3-complete/`. The normal suites include `01-opening-skip-intro`; both reduced suites show Begin because reduced motion starts beyond `OPENING_BEGIN_START` and the Skip control is drawn only before that threshold. Do not fabricate an unreachable reduced-motion pose. This composition pass does not establish fine-print legibility, target-GPU lighting, or interactive behavior. The per-state ledger and provenance are in the P0 packet. The eleven user-supplied images remain context only: their build/motion/canvas provenance is unknown and they do not replace harness evidence.

### Review rubric

For every capture record: reference file; page/state; screenshot size; focal point; background crop/value; panel edges; text/contrast; button hierarchy; visible versus hit rectangle; modal z-order; selected/disabled/locked meaning; motion/reduced-motion result; defect ID; severity; fix owner/action. Do not write “matches” unless the key reference cues are visible in the composed screen and the interactions still work.

**Exit:** a page-by-page defect list with screenshots, not a general impression such as “looks off.”

## 3. Workstream plans

Page streams can be validated while the P0 evidence gate remains open; keep implementation, runtime checks, and visual acceptance as separate statuses. P2 page-fix implementation is now complete and has been explicitly confirmed by the user, satisfying the P3 sequencing gate. Work top-to-bottom by severity, not by asset availability; continue P3 only for documented visual gaps.

### P2 execution method and quality gates

P2 is a reference-led, page-by-page correction pass—not a blanket rewrite or an asset-generation sprint. Follow the page order in §5, but adjust priority when a confirmed high-severity issue blocks multiple screens. For each page:

1. **Anchor to evidence:** map each applicable reference to the live page/state and write a short delta list for composition, crop, hierarchy, contrast, typography, control placement, and state meaning. Use the reference-study/acceptance files and current source together; distinguish confirmed mismatch from unverified assumption.
2. **Find the root cause:** classify each delta as layout/geometry, rendering/style, missing or unsuitable art, 3D/material/lighting, VFX timing/legibility, data/state presentation, or input behavior. Fix the cause in its narrowest layer; do not use an image or animation to hide a hitbox, text, or state problem.
3. **Choose the lightest suitable implementation:** reuse current code/assets first. Use 2D drawing/textures for flat composition and authored illustration; use a 3D mesh only when depth, silhouette, parallax, rotation, or real light response materially improves the reference match. Prefer shared meshes/materials with data-driven profiles over near-duplicate models for each page/tier. Reuse the FX director, atlas, shader and event hooks; add a new effect only for a missing, legibility-safe event cue.
4. **Generate art only against a named gap:** define its screen role, silhouette, palette, crop/empty-space, resolution and fallback before generation. Generate original, text-free source art; inspect its crop and contrast against the reference; integrate through the existing asset path, document provenance in the manifest, and avoid committing review captures or large temporary renders.
5. **Keep the runtime lean:** preserve lazy loading and deferred page viewports; share textures/materials/geometry where appropriate; avoid duplicate high-resolution assets, unnecessary SubViewports, heavy overdraw, excessive particles, and per-frame allocations. Keep a simple fallback and bound effect lifetimes. Do not claim a performance win without measurement.
6. **Protect behavior:** keep authoritative state/rules separate from presentation; draw, click, hover and keyboard-focus geometry must come from the same constants/helpers. Preserve stable IDs, saves, costs, rewards, modal priority and reduced-motion equivalents. Add/update source-level smoke assertions with each behavior/geometry change.
7. **Report honestly:** static parse/diff checks are not renderer evidence. Agent-led screenshot capture now works through the custom Godot 4.7 + SwiftShader Vulkan path; record that it is software rendering, not a target GPU/interactive desktop. Keep exact run manifests and review flags. Do not label a page visually accepted without the required composed render and review, and preserve every remaining matrix gap explicitly.

A page slice is implementation-ready when the reference deltas have corresponding scoped fixes, matching input/focus behavior and source-level assertions, and the asset/logic/performance decisions are documented. Renderer acceptance remains a required, open project gate: continue agent-led attempts to capture/review composed screens in this workspace; do not hand routine checks to the owner or label a page visually accepted without a composed render and review. Any page-specific defects found there return to the relevant P2 workstream.

### W1 — Shared shell, headers, navigation, and panels

**Current anchor:** `_draw_desktop_header`, `_draw_desktop_navigation`, `_draw_resource_pill`, `_draw_button`, `_draw_ornate_panel`, `_draw_window_chrome`, `_draw_tab` in `scripts/desktop.gd`.

**Reason:** this chrome appears across almost every page. A mismatch here multiplies across the game; a single consistent fix improves many screens. Conversely, changing a shared nine-slice or button can cause widespread clipping or text shifts, so verify it on large, small, and modal controls before propagating.

**Plan:**
1. Compare the resource strip, title area, active navigation slab, inactive nav items, menu, and motion control with the references.
2. Check panel insets at narrow, wide, tall, and short rectangles; check title-bar/close-button alignment and hover/focus states.
3. Compare label baselines and text wrapping on primary actions, tabs, disabled actions, and resource pills.
4. Keep compact controls on the compact face unless the screenshot proves they need the large ornate treatment.
5. Fix a shared primitive once, then regression-check at least one page and one modal using it.

**Assets:** existing `assets/ui/buttons/*-ornate.png`, `assets/ui/kit/ornate-panel-9.png`, `resource-chip.svg`, shared close/title assets. No new image is currently confirmed necessary. Generate a new surface only if the reviewed defect is material quality/ornament—not bad sizing, crop, or contrast.

**Acceptance:** shared chrome has the same visual language on all destinations; close buttons and action labels are legible; nine-slice corners do not stretch; hover, selected, disabled, and focus states remain distinct; navigation and modal click tests stay aligned.

**First slice status:** source/runtime implemented and composition-reviewed across the four P3-aware full suites. Each suite contains More, Audio Settings, guide/history, Card Info, retreat, and result-overlay states; all 12 contact sheets covering the 24 state-group composites were reviewed, with no new shared-shell overlap or clipping defect identified. The shared dock, distinct hit rectangles, focus, and modal/input isolation are covered by `tests/desktop_smoke.gd`; screenshots do not prove interaction or fine-print legibility. No new art/effect asset was needed, and P0 is not accepted.

### W2 — World hub, opening, and secondary navigation

**Current anchor:** `_draw_opening_intro`, `_draw_desktop_world`, `_draw_world_marker`, `_draw_desktop_header`, `_draw_desktop_navigation`; `tests/desktop_smoke.gd`.

**Reason:** the hub is the first playable screen and establishes the game's hierarchy. It must make the next action obvious without hiding exploration or changing where destinations route.

**Plan:**
1. Check the campaign focal point, destination markers, resource information, page indicator, swipe/drag affordance, and visible destination list against the world reference.
2. Check both world pages during the transition, not just at rest; verify there is no seam/gap and marker clicks still map to their artwork.
3. Verify the opening's skip/begin, Escape/Enter/Space, first-run persistence, and reduced-motion still state.
4. Ensure menu and audio overlays own pointer/keyboard input while open.

**Assets:** the world paintings, marker icons, resource icons, and opening material already exist. No new world painting is planned until a screenshot identifies a missing focal/legibility detail.

**Acceptance:** a first-time player can identify the campaign route and all visible destinations; no marker drifts during swipes; all supported opening paths exit cleanly; secondary navigation still routes to the same pages.

**Current status:** World/opening source slice implemented and partially renderer-reviewed. The four P3-aware full suites cover both normal-motion Skip/Begin poses, both World pages, and the settled transition at 1920×1080 and 1600×900; both reduced-motion suites show Begin, both World pages, and the settled transition. Reduced motion starts at Begin by source design, so Skip is not reachable in that mode. Transition/input behavior remains covered by desktop smoke, not stills. Existing page-arrow hit rectangles, live currency/progress, route IDs, swipe geometry, navigation, and modal ownership are unchanged. No new art was needed. This is not whole-page or P0 acceptance.

### W3 — Campaign overview and selected-biome route

**Current anchor:** `_draw_desktop_campaign`, `_draw_campaign_map`, `_draw_campaign_details`, `_draw_campaign_node`, `_campaign_edges`, `CAMPAIGN_ROUTE_BACKDROP_PATHS`; `tests/desktop_smoke.gd`, `tests/campaign_flow_smoke.gd`.

**Reason:** this is both a progression surface and a large art-led view. Players must see where they are, which stages are open, what a selection does, and how to return—without art or map hotspots overriding authoritative progression rules.

**Plan:**
1. Compare the overview and selected-region view directly against `image-13.png` and `image-12.png`: art crop/value, hotspot placement, breadcrumb, per-biome progress, route edges, heraldic labels/markers, selected-node summary, enemy preview, rewards, and primary action.
2. Review frontier, locked, cleared, optional-fork, guardian, event, rest/cache, and battle states. Confirm text explains state even when color/motion is unavailable.
3. Confirm camera zoom/reverse zoom, interruption, reduced motion, pointer translation, and HUD/navigation exclusion.
4. Only if the shared route template visibly fights a region's landmarks, author per-biome screen-space coordinates from that region's actual plate. Do not change the progression graph to fit artwork.
5. Reconcile stale route-presentation prose in `rules/CAMPAIGN_MAP.md` and `GAME_RULES.md` only when it conflicts with the approved visual treatment; preserve valid stable-ID, migration, reward, and graph rules.

**Assets:** the original world map and ten processed route plates already exist. Use them where they support the reference-led composition; generate or replace art only to close a specific visible gap, not to compensate for layout or contrast issues. Any changed plate must remain original, text-free, documented, and mapped to the correct live biome.

**Acceptance:** all ten hotspots remain distinguishable/clickable; overview roads and selected-region links reflect the existing progression graph; locked nodes cannot start; valid frontier actions are obvious; all labels/details are legible at supported sizes; all 100 stable IDs, hit rectangles, save/migration behavior, and reduced-motion rules remain unchanged.

**Current visual evidence:** P3-aware full suites in all four size/motion cells contain overview, frontier, locked-neighbor, event, selected-route, and battle-detail states, with the adjusted two-column/five-row enemy preview. Broad composition scans across all four runs found no new crop/overlap blocker. Tiny-copy legibility at target hardware/scale remains part of P0 review. The smoke suite checks all ten biome profiles and geometry but does not replace those gates.

### W4 — Deck builder, collection, and card-detail modals

**Current anchor:** `_draw_desktop_deck`, `_draw_deck_hero`, `_draw_deck_detail`, `_draw_coll_card`, `_draw_card_info_window`, `_draw_card_info_skill`, `_draw_card_info_artifact`; `tests/desktop_smoke.gd`.

**Reason:** this is the game's preparation surface. The hero, eight battle slots, ownership, filters, and upgrades must be distinguishable at a glance; a beautiful card grid that obscures lineup order would harm play rather than help it.

**Plan:**
1. Check hierarchy of hero/leader, ordered lineup, collection, filters, and available/sealed capacity.
2. Check dense and sparse collections, every filter/page, hover versus click focus, and identity/rarity/stat line wrapping.
3. Review the card-info window: portrait/frame, skill, element, six equipment slots, equip/unequip, upgrade, add/remove/reorder, and nested modal close/back behavior.
4. Verify sealed cards route to Summon and no decorative action accidentally intercepts input.
5. Request specific portrait or icon art only when a rendered fallback causes a confirmed identity/legibility gap; don't create a large roster batch to compensate for a layout issue.

**Assets:** hero portrait, card faces/frames, deck-room backdrop, skill icons, equipment icons, and lazy-loading fallback/cache already exist. No additional art is currently required.

**Acceptance:** all eight lineup slots and order are visible; filters and pagination retain their current semantics; details expose live stats and actions; modal layers close correctly by visible affordance and Escape; selection/hit geometry matches.

**Current status:** Deck source slice is implemented; full-lineup, filters, Card Info, skill and relic subpanels appear in the four P3-aware full suites. Broad composition scans found no collection-row clipping or modal overlap; desktop smoke covers filters/paging, Card Info add/remove/reorder, sealed-card routing, and shortcut geometry. This is not W4/P0 visual acceptance.

### W5 — Four summon portals, odds, and reveal

**Current anchor:** `_draw_desktop_summon`, `_draw_summon_ritual`, `_draw_summon_portal_signature`, `_build_summon_gate`, `_update_summon_portal`; `SUMMON_PORTAL_PROFILES`; `shaders/portal_vortex.gdshader`; `tests/summon_ui_smoke.gd`.

**Reason:** tier identity should feel intentional while the rules stay transparent and the saved receipt remains authoritative. One detailed 3D arch/core can establish depth; shaders, materials, particles, lights, and ring/anchor geometry are the correct tools for animated magic. Four complete models are justified only if the tiers need genuinely different structural silhouettes.

**Plan:**
1. Review Verdant/Azure/Violet/Rainbow side-by-side at idle and during channel: chamber identity, portal visibility, text contrast, featured cards, pity, costs, and focal balance.
2. Check each profile's ring layout, rune/anchor motif, vortex pattern, motes/sparks, glow, camera offset, and key/rim lights. The Rainbow tier should be the most spectacular without obscuring controls or results.
3. Review the live odds/pool modal, close/outside/Escape behavior, reveal order, skip, reduced motion, and banner-switch behavior.
4. Tune only from screenshot evidence. If the frame silhouette is still too generic after material/effect tuning, prototype one structural variant; do not add a model for each particle or shader effect.
5. Preserve commit-before-reveal, existing banner odds/pity/token costs, receipt sequence, and smoke-test coordinates.

**Assets:** four matching 1920×1080 chamber plates, four glow textures, sigils, summon circle, arch/core GLBs, vortex shader, and FX sprites are already present. No new summon art is currently confirmed necessary. A new texture/model is allowed only for a documented rendering gap.

**Acceptance:** four distinct views/effects/light profiles are perceptible at a glance; rates/pity/costs remain readable and live; all banner selection and reveal states work; reduced motion is static but informative; game/save data is untouched.

**Current status (2026-12-23):** the four source profiles and chamber plates remain implemented. The references `image-16.png`–`image-19.png` were reviewed for shared altar layout and tier identity. Reference-led inspection first found the opaque core/arch competing with the circular vortex; subsequent composed captures exposed a concrete shader mapping defect: Godot's `CylinderMesh` front cap occupies a quarter-sized UV island centered at `(0.25, 0.75)`, while the shader treated UV as a full centered square. The shader now remaps that cap to a unit disk, making the tier vortex legible. The existing GLB core is smaller and translucent, and the screen-space sigil stays behind the 3D portal. Reduced-motion review also caught static SubViewports becoming internally disabled after one `UPDATE_ONCE`; banner/phase state now rearms them by toggling through `UPDATE_DISABLED`. P3-01 added one deterministic contact mask beneath the gate and a single bounded Summon shadow key; no tier models, existing Town/Arena lights, or authoritative rules changed. `tests/summon_ui_smoke.gd` asserts face/core depth ordering, aperture/core sizing and translucency, tier-specific shader state, reduced-motion viewport refresh, live rates/chances, previews, pity/cost, modal input, receipt/skip, shadow placement/budget, and save-state preservation. It and summon transaction smoke pass. P3-aware full suites now cover all four size/motion cells; P3-01 also has targeted Summon recaptures at the baseline targets. Broad composition review found no new coarse blocker and compared all four idle tiers against the reference cues, but remains software-renderer evidence, not formal page/P0 acceptance. `VIS-10` lighting remains separately hardware-qualified.

### W6 — Artifacts and collection inventory

**Current anchor:** `_draw_desktop_inventory`, `_draw_inventory_ledger`, relic paging/equip/upgrade rectangles; `tests/desktop_smoke.gd`, `tests/shop_transaction_smoke.gd`.

**Reason:** ownership, equipped state, rarity, set progress, and upgrade affordability are the collection's primary meanings. Overflow or ambiguous state could make players believe an item vanished or that an unavailable action is valid.

**Plan:**
1. Review empty, small, one-page, multi-page, and full collection sizes. Confirm ledger counts and paging respond to live data.
2. Check equipped/unequipped/owned state, rarity distribution, set-piece progress, cost, upgrade cap, and visible CTA alignment.
3. Test card selection context and modal/popup layering; ensure the selected card and relic remain identifiable when details open.
4. Keep rarity/price/effect values derived from state, not baked into images.

**Assets:** archive backdrop, relic icons, rarity frames, ornamental surfaces, and ledger UI already exist. Generate a new icon only for a specific missing/ambiguous relic identity seen in a real capture.

**Acceptance:** no owned relic is clipped or unreachable; ledger and visible cards agree; every action is enabled/disabled correctly; paging, equip, and upgrade rectangles match their drawn controls.

**Progress (2026-12-23):** `image-20.png` informed the selected-card rail, three larger relic cards, live-data ledger, and collection/paging footer. The source keeps values state-driven and drawing/hit rectangles shared; desktop smoke covers empty through full collections, paging, wrapping, equip/upgrade states, and persistence. The custom Godot desktop smoke and `tests/shop_transaction_smoke.gd` pass. The four P3-aware full suites contain sparse, full, equipped, and unequipped Inventory captures; broad composition scans found no new clipping or ledger/card mismatch. The earlier maxed-faction fixture correction changed test setup only. W6 has composed evidence in all four size/motion cells but remains unaccepted as part of the overall P0 gate.

### W7 — Market and Shop

**Current anchor:** `_draw_desktop_shop`, `_draw_market_crates`, `_draw_desktop_store`, `_draw_tab`, `_market_buy_rect`; `tests/shop_transaction_smoke.gd`, `tests/desktop_smoke.gd`.

**Reason:** purchase surfaces need unambiguous offers and prices. The key failure mode is a polished card whose status/cost/action does not match the transaction model.

**Plan:**
1. Review Relics/Tokens tabs, rarity order, pagination, affordability, owned state, purchase feedback, and currency ledger.
2. Review the Shop modal's daily/weekly/supply offers, claimed/unclaimed/insufficient states, close methods, and page behind its veil.
3. Confirm purchase FX is anchored to the purchased offer and reduced motion does not hide success/failure text.
4. Recheck transaction/save-failure behavior with the existing state tests; presentation fixes must not change costs or grants.

**Assets:** market-hall backdrop, offer art, token-pack cards, UI frames, buttons, and store background already exist. Do not generate more item art until a concrete visual identification gap is demonstrated.

**Acceptance:** each offer shows the correct live state, cost, and CTA; no offer is clipped; page and tab hitboxes match; success and failure are textually clear; transactions remain save-backed and unchanged.

**Progress (2026-12-23):** W7 source/runtime checks cover rarity-ordered 4×3 paging, live affordability/ownership/save-blocked states, exact hitboxes, stable sale IDs, and transaction rollback. `image-23.png` is a mixed-rarity illustrative grid rather than an ordering requirement; preserve deterministic rarity/name order and authoritative prices/grants. `scripts/desktop.gd` refreshes loaded `StandardMaterial3D` textures, re-arms reduced-motion viewports, and isolates each showcase with `own_world_3d = true`; `desktop_smoke` forces the fallback/load path and verifies distinct rendered view images. The four P3-aware full suites include Relics/Tokens, affordability, and Shop modal states; the distinct Aegis Plate, Bone Flute, and Bone Idol thumbnails remain visible. All 73 icon paths exist and first-page 2D relic icons load. `VIS-09` is **fixed**: text-sized navy title wells mask only the intersecting top rail for Daily Offer, Weekly Bundle, and Supplies, with a thin brass rule. The title-well correction is present in the corresponding post-fix states across all four P3-aware suites; geometry smoke asserts panel containment and no overlap with actions/offer content. The completed contact-sheet review across all four P3-aware suites found no new market/shop crop or offer-state defect. No art, currency, or game rule changed; P0 remains open for other reasons.

### W8 — Town, factions, and secondary destination pages

**Current anchor:** `_draw_desktop_town`, `_draw_town_services`, `_draw_town_records`, `_draw_town_factions`, War Table and destination routing; `tests/desktop_smoke.gd`.

**Reason:** town is a routing hub and progression menu. A visually clear town prevents secondary systems from feeling disconnected while keeping all action routes consistent with the world-map markers.

**Plan:**
1. Review Services/Records/Factions tabs, selected underlines, hero stats, faction level/cost/boost, disabled-at-cap, and CTA/hit targets.
2. Verify War Table, Market, Summon, Forge/Artifacts routes and all back paths.
3. Check the medallion viewport is created only when needed, remains bounded, and parks under reduced motion.
4. Ensure the service list and Town Hall overlay do not conceal the common resource/navigation shell.

**Assets:** Town Hall and service illustrations/icons are already in the kit. Generate nothing unless the renderer reveals a missing destination identity or unreadable service card.

**Acceptance:** every destination opens the same system as its world marker; all three tabs are readable and keyboard/mouse operable; faction costs/levels are live; inactive 3D viewports do not animate.

**Source/runtime and visual evidence (2026-12-23):** `tests/desktop_smoke.gd` passes and checks Town/world-marker routes, tab geometry, lazy Records viewport lifecycle, faction affordability/caps, title-well bounds, and keyboard focus. P3-aware full suites in all four size/motion cells contain Town Services/Records/Factions and Arena selection; the title-rail corrections are visible in all four matrix cells. A native C++ `DeckLightRig` creates the Town/Arena/Battle/Market/Summon preview lights with the original authored colors, energies, ranges, and transforms. Town/Arena/Battle/Market and non-P3 Summon viewports retain zero-shadow budgets; only the P3-01 Summon Gate opts into one bounded directional key, while its fills remain unshadowed. The quota is smoke-tested. `VIS-10` remains provisional: the subjects still look unusually bright on SwiftShader CPU Vulkan, which is not suitable evidence to tune production lights. No supported GPU renderer is available here; keep the comparison open rather than claiming W8/P0 acceptance.

### W9 — Sparring pit and unit picker

**Current anchor:** `_draw_desktop_sparring`, `_draw_sparring_info`, `_draw_sparring_picker`, six stand/card helpers; `tests/desktop_smoke.gd`, `tests/sparring_smoke.gd`.

**Reason:** six slots have several visually distinct states and a time-based action. If locked, empty, drilling, ready, and busy-unit states look alike, players can misread cost, assignment, and claim timing.

**Plan:**
1. Review all six slots together in each state; verify enough contrast between state and background while preserving the shared environment.
2. Check stand/unit art scale, name/stats/timer, assignment and unlock CTA, price and chain-lock explanation.
3. Review picker dense roster, page controls, unavailable units, selection, Escape, close, and return focus.
4. Check ready transition and reduced-motion result; keep training duration and rewards unchanged.

**Assets:** the castle-yard backdrop, transparent training stand, unit frames/portraits, and picker shell already exist. Generate a new stand or unit illustration only for a demonstrated silhouette/recognition problem.

**Acceptance:** every slot state is named and distinguishable without motion/color alone; picker reaches all owned units by pointer and keyboard, skips busy units during focus traversal, and exposes visible focus for units, paging, and Close; action/cost/timer hitboxes match; training state remains authoritative.

**Source/runtime and visual evidence (2026-12-23):** `tests/sparring_smoke.gd` and the Sparring desktop assertions pass. The four P3-aware full suites cover locked/empty/detail, drilling, ready, and picker states. Broad composition scans found no new slot-state or modal clipping; interactive pointer/focus review at an actual scaled desktop remains open. SwiftShader CPU Vulkan evidence does not close W9/P0.

### W10 — Arena, battle board, and results

**Current anchor:** `_draw_desktop_arena`, `_draw_desktop_battle`, `_draw_battle_field`, `_draw_desktop_card`, `_draw_results_overlay`, `scripts/battle.gd`, `scripts/fx_director.gd`; `tests/desktop_smoke.gd`, `tests/arena_flow_smoke.gd`, `tests/battle_smoke.gd`, `tests/battle_presentation_smoke.gd`, `tests/reward_transaction_smoke.gd`, and `tests/pass8_battle_fx_probe.gd`.

**Reason:** visual effects must clarify attacks, targets, status, and outcome—not cover the playable cards. Combat readability and reward correctness outrank spectacle.

**Plan:**
1. Review battle at idle with all occupied slots, selected attacker, legal/invalid targets, reserve rows, and active status icons.
2. Inspect projectile/lunge/impact/status timing and stacking; make sure cards, HP, target, and text remain readable at all points.
3. Review Arena bout choices and rival identity before battle begins.
4. Review victory, defeat, reward chest, survivor stars, coins, continue, retreat confirmation, and pending-save states.
5. Check reduced motion at all event types; remove travel/flash without removing state or success/failure confirmation.
6. Use the existing VFX atlas/tests for code-level shape checks; only commission another sprite if the real compositor shows an indistinct event.

**Assets:** battle backdrop, element VFX atlas, projectile sprites, status/rarity icons, arena/pedestal models, chest/medallion, and FX director exist. No broad asset batch is justified before screen review.

**Acceptance:** attacks and status remain attributable to the correct slot; effects never hide key stats; all result values match authoritative state; reward/save failure remains recoverable; reduced motion retains a clear static result.

**Source/runtime and visual evidence (2026-12-23):** targeted W10 suites pass, including `desktop_smoke`, `arena_flow_smoke`, `battle_smoke`, `battle_presentation_smoke`, `reward_transaction_smoke`, and `pass8_battle_fx_probe`. The four P3-aware full suites contain Arena selection, battle idle/selection/target/status, victory/defeat, and pending-save frames. Smoke coverage preserves target/hit rules, transaction rollback/retry, and reduced-motion contracts. Native C++ `DeckImpactEffect`, `DeckArcMotion`, `DeckFrameBeam`, and `DeckLightRig` supply bounded presentation effects/lights; the per-viewport light rig enforces an explicit zero-shadow default and capped opt-in budget. Debug/release GDExtension builds and native integration smoke passed. No target-GPU frame-time or shadow-performance claim is made; software-Vulkan stills do not constitute interactive or production-lighting sign-off.

### W11 — Cross-cutting modal, input, resolution, and accessibility audit

**Current anchor:** `_is_interactive`, `_hovered`, `_desktop_click`, Escape/unhandled key routes, `_draw_window_chrome`, modal state; all UI smoke suites.

**Reason:** screen art can be correct while the game feels broken if an invisible control intercepts input or a modal leaks hover/clicks to the page behind it. This is a cross-screen regression risk, not a cosmetic afterthought.

**Plan:**
1. Build a control map from every screenshot: drawn rect, page offset, click rect, hover rect, keyboard equivalent, modal priority.
2. For every modal verify close button, Escape, click-outside if supported, and no underlying page action while the veil is active.
3. Check pointer location/highlight and focus/navigation at 1920×1080 and 1600×900; verify resize never strands hit areas.
4. Audit reduced motion: no travel, shake, flash, or moving portal; preserve persistent highlights, labels, confirmations, and result state.
5. Add/update smoke assertions when a rectangle changes; keep tests code-level and do not call them renderer validation.

**Assets:** none expected. Input/hover defects are code/geometry problems and must not be “fixed” with more art.

**Acceptance:** every visible action has one intended hit area; modal input is isolated; Escape/back is predictable; keyboard-accessible paths show focus; reduced motion keeps all critical information.

**Source/runtime and visual evidence (2026-12-23):** `desktop_smoke`, `summon_ui_smoke`, and `sparring_smoke` pass. Runtime coverage includes logical/output scaling, page hitboxes, modal close/Escape/outside-click and input isolation, focus/return paths, transition input ownership, keyboard access, and reduced-motion behavior. The four P3-aware full suites include the shared shell and overlays, while the eleven user images remain supplemental references only. Broad composition scans are complete, but no still proves input behavior; real interactive pointer/focus behavior at a scaled desktop remains smoke-tested rather than visually demonstrated. Do not call W11 or P0 accepted from screenshots alone.

### W12 — Startup/resource/performance evidence

**Current anchor:** lazy texture cache and deferred page-only `SubViewport`s; `tools/profile-desktop-startup.gd`.

**Reason:** eager portraits and hidden 3D renderers can affect launch and first use, but source counts/file sizes are not performance measurements. Do not trade correct fallback art or responsive first visit for an unmeasured optimization.

**Plan:**
1. Preserve lazy-load placeholder/cache/eviction tests and viewport-on-first-visit behavior.
2. When runtime review is available, record cold launch, warm launch, first Deck/Summon/Arena/Town visit, viewport activation/inactivation, and GPU frame behavior on the same machine/resolution.
3. Only optimize after a measured bottleneck; separately verify first-use latency and fallback behavior.
4. Never report file size, preload count, or static timing as a measured speedup.

**Assets:** no asset changes unless measurements identify an expensive resource and product direction approves a compatible alternative.

**Acceptance:** report includes machine, engine version, cold/warm conditions, sample count, and raw timings; inactive viewports stay inactive; art remains visible during lazy loads.

**Headless evidence and measured change (2026-12-15):** Linux 6.1.158+ x86_64 sandbox; CPU/GPU model not captured; `/tmp/godot-src/bin/godot.linuxbsd.editor.x86_64`, Godot `4.7.stable.custom_build`; headless CLI. Before/after are three independent process launches each, same build/project/flags, with imported resources and OS caches retained. These are not controlled cold-OS and warm-OS runs, and headless has no output resolution/GPU frame timing.

The measured scene resource-load stage exposed a real startup cost. I changed ten page-only backgrounds (Battle, Town, Vault/Codex, Archive, Campaign overview, Arena, Market, Sparring, Store and Summon circle) plus five high-resolution skill icons from static preloads to the existing lazy texture cache. Each draws with an already-loaded, visually related fallback while the requested production texture loads asynchronously; the first-use path checks cover Campaign, Market, Battle, Summon circle and skill art. In `scripts/desktop.gd`, unique static-preload source bytes fell from 55,650,846 (87 resources) to 19,221,360 (72 resources); this is a source-file inventory, **not** a decoded-memory measurement.

| Startup stage (ms) | Before S1 | Before S2 | Before S3 | After S1 | After S2 | After S3 | Median before → after |
|---|---:|---:|---:|---:|---:|---:|---:|
| Scene resource load | 5329.982 | 5417.233 | 5252.758 | 3793.942 | 3789.252 | 3845.984 | 5329.982 → 3793.942 (−28.82%) |
| Scene instantiate | 1.495 | 1.542 | 1.472 | 1.424 | 1.407 | 1.341 | 1.495 → 1.407 |
| Ready | 5.838 | 6.202 | 5.848 | 5.545 | 5.944 | 5.732 | 5.848 → 5.732 |
| First process frame | 5343.260 | 5431.146 | 5265.913 | 3806.774 | 3802.753 | 3859.105 | 5343.260 → 3806.774 (−28.76%) |

Every run reported zero async texture requests, zero lazy-cache entries, and zero page viewports at boot. The first process frame tracks the same large load-stage reduction; it is not GPU frame time. The remaining ~3.8 s scene load is still material and is not attributed to one individual resource by this probe; no additional optimization is claimed without a narrower measurement.

For newly deferred textures, each first request returned the fallback and each resource completed into the cache:

| Resource | Request-return ms (S1/S2/S3) | Ready ms (S1/S2/S3) | Frames to ready (S1/S2/S3) |
|---|---|---|---|
| Campaign overview map | 0.223 / 0.194 / 0.220 | 103.502 / 103.448 / 103.459 | 15 / 15 / 15 |
| Market backdrop | 0.185 / 0.187 / 0.190 | 89.724 / 89.741 / 89.710 | 13 / 13 / 13 |
| Battle backdrop | 0.188 / 0.206 / 0.209 | 89.609 / 89.648 / 89.619 | 13 / 13 / 13 |
| Scorch skill icon | 0.193 / 0.214 / 0.197 | 96.575 / 96.533 / 103.485 | 14 / 14 / 15 |
| Summon circle | 0.196 / 0.194 / 0.199 | 82.771 / 82.778 / 82.800 | 12 / 12 / 12 |

First construction of page viewports was also sampled three times in headless mode (construction ms; the probe's next-frame value is excluded here): Arena 0.735/0.644/0.659 (median 0.659), Battle 2.585/2.472/2.596 (2.585), Shop 5.468/5.411/5.563 (5.468), Summon 37.531/37.170/39.919 (37.531), Town 0.376/0.348/0.416 (0.376). Existing viewport activation/parking smoke coverage remains in place. Godot still emits dummy-physics fallback and exit-time ObjectDB leak warnings; all profile runs exited 0.

**Status:** the headless startup/resource profile is source/runtime checked, but it is not a controlled cold/warm hardware benchmark and reports no GPU frame timing. The host still lacks `DISPLAY`/`WAYLAND_DISPLAY`, Xvfb/Weston, `/dev/dri`, and a physical GPU. The earlier dummy `--write-movie` path failed in dummy texture storage (`Parameter \"t\" is null`, signal 11); that failure is historical and did not block the separate screenshot path. Composed captures now render through a custom headless-display + Vulkan Forward+ + SwiftShader CPU build, as documented in the P0 packet. W12 remains a **headless startup/resource profile only**; do not use it as renderer acceptance or a general launch-performance claim.

### Evidence-led recheck of VIS candidates (23 December 2026)

The eleven supplied `Screenshot_*.png` images are present in `/tmp/arena-coding-uploads/` and were reviewed as supplemental context; their build/motion/canvas provenance is unknown. This section now combines current source/runtime checks with the explicitly identified custom-render capture reviews below. It supersedes older wording that the supplied images or composed captures were unavailable.

- **VIS-01:** Inventory, Market, and Sparring draw one non-repeating opaque scene plate; `_draw_page_backdrop` adds a shared veil/mist/light treatment, not another room. The full 1920 normal captures and Market/Sparring page captures do not reproduce a duplicated-room draw. The old user-screenshot impression is not attributed to a current source defect; no art change is justified.
- **VIS-02:** relic/token eligibility and labels share tested state-to-copy helpers. Current post-fix 1920 normal and 1600 reduced Market captures show `NEED COINS` below price and `BUY`/`BUY TOKENS` when affordable; smoke covers exact-price and save-blocked states. The old supplied screenshot's build remains unknown, so its discrepancy is not attributed to the current build.
- **VIS-03:** the desktop smoke verifies all 73 icon files and waits for the twelve first-page 2D Market wells to load distinct non-fallback textures. The settled P3-aware full-suite captures show the individual 2D art. The separate three 3D showcase vignettes had a fallback/world-isolation bug tracked and fixed as `VIS-08`; no relic-art asset gap was found.
- **VIS-04:** all twelve Deck collection rectangles pass source-smoke bounds checks at 1920×1080 and projected 1600×900. The four P3-aware full suites keep the collection above the navigation rail; broad composition scans found no clipping. This cue is reviewed, not a page/global acceptance claim.
- **VIS-05:** the 66px name well/6–8px text was reflowed from three columns to two columns/five rows, retaining all nine names, portraits, strength/type, and leader marker; smoke checks all ten biome profiles and both target-size bounds. The selected-route layout is reviewed in all four P3-aware size/motion cells. The compact text still needs ongoing legibility scrutiny; the correction is not page acceptance.
- **VIS-07:** the shared right-side Menu/Audio dock preserves separate hit rectangles and behavior; smoke verifies enclosure, non-overlap, focus, and modal routing. The four P3-aware full suites contain page and overlay states with the dock. This cue is visually reviewed on selected frames, but not a global shell acceptance claim.
- **VIS-08 — Market 3D showcase icons (S2, resolved in current source):** pre-fix image 27 showed the shared shop-chest fallback. Texture completion did not update the stored `StandardMaterial3D`; after that was corrected, the three showcase SubViewports still shared one `World3D` and rendered the first relic in all slots. `_poll_async_textures()` now refreshes materials and re-arms active reduced-motion viewports, and each Market showcase uses `own_world_3d = true`. Desktop smoke forces the fallback-to-load sequence and checks distinct viewport pixel data. The four P3-aware full-suite Market frames show distinct Aegis Plate, Bone Flute, and Bone Idol art. No art/economy/rules changed.
- **VIS-09 — Shop heading/frame intersection (S3, resolved in current source):** previous Shop-modal captures showed ornate rules crossing `DAILY OFFER`, `WEEKLY BUNDLE`, and `SUPPLIES`. A shared text-sized navy title well with a thin gold lower rule now masks only the collision area. The correction is visible in the corresponding Shop-modal states across all four P3-aware suites; the rails no longer cross the headings. `tests/desktop_smoke.gd` asserts panel containment and separation from action/offer content. No hit geometry changed.
- **VIS-10 — Records/Arena 3D brightness (S2 candidate, provisional and unresolved):** all four P3-aware full suites continue to show near-white/lime highlights on the Town Records medallion and Arena totem. `DeckLightRig` creates the authored `DirectionalLight3D`/`OmniLight3D` nodes natively but preserves existing light values and the zero-shadow runtime budget; P3-01's single Summon key is separately scoped and does not tune these scenes. All captures use SwiftShader CPU Vulkan. No display session or `/dev/dri` device is available here for a suitable hardware-renderer comparison, so do not attribute/tune from these images; keep the risk open as a P0 hardware-renderer gate.
- **VIS-11 — Town Records/Arena title rail crossing (S3, resolved in current source):** the ornamental rail crossed `RECORDS OF THE ROAD`, `CIRCUIT TOTEM`, and the three Arena bout titles. The shared panel-heading helper now masks only the text-sized rail segment with a navy well and brass rule. The four P3-aware suites show the correction across all four size/motion cells. `tests/desktop_smoke.gd` asserts the wells remain within panels and clear viewports, portraits, rival copy, and action buttons. No gameplay or hit rectangles changed.
- **VIS-12 — Summon vortex aperture/profile refresh (S2, resolved in current source; formal P0 page acceptance still open):** the reference comparison identified a center/scale mismatch because the shader assumed full-square UVs rather than the `CylinderMesh` front-cap UV island. The vortex now maps the actual cap UVs to a unit disk; the existing core mesh is smaller and translucent; banner/phase changes rearm the reduced-motion one-shot viewport. `tests/summon_ui_smoke.gd` asserts aperture/core fit, transparency, reduced-motion rearming and profile color, and no summon-state mutation. The four P3-aware full suites show all four portal palettes; P3-01's contact shadow/key is independently covered by targeted Summon recaptures at the baseline targets and by the new full suites. The shadow is a separate grounded-contact correction, not part of the VIS-12 aperture fix.

**Market ordering decision:** `image-23.png` is a mixed-rarity illustrative grid, not a sort/filter state or explicit item sequence. The current subtitle promises rarity sorting and `_shop_sale_items()` sorts by rarity, then name; smoke now asserts both. Keep that order and the authoritative sale/currency rules unchanged; the sample order is not a product requirement. No new image was generated.

Evidence above includes source/runtime checks and composed software-Vulkan captures from all four P3-aware full suites, plus P3-01 Summon recaptures at both baseline targets. P3 is complete and retired as active work. The visual capture matrix is covered, but P0 acceptance remains open for interactive scaled-desktop review, fine-copy disposition, and hardware-renderer review of the provisional `VIS-10` lighting finding. See `UI_REDESIGN_VISUAL_ACCEPTANCE_PACKET.md` for paths and provenance. Screenshots do not replace input/transaction tests or target-hardware review.

## 4. Asset generation and integration policy

### Current asset decision

The repository already has original backgrounds and kit pieces for World, Deck, Campaign routes, Summon, Inventory, Market, Sparring, Battle, and several models/VFX. **No new image or model was confirmed necessary for P2.** P3-01 identified the narrower Summon Gate gap: the transparent viewport had no contact shadow on its painted chamber plate. The scoped contact-shadow mask and one-key shadow treatment are documented in [`UI_REDESIGN_P3_ASSET_AND_PRESENTATION_PLAN.md`](UI_REDESIGN_P3_ASSET_AND_PRESENTATION_PLAN.md). The four size/motion cells now have capture evidence; remaining P0 blockers are interactive scaled-desktop review, fine-copy disposition, and renderer-sensitive hardware evidence—not a reason for broad asset generation. The expanded audit confirmed no second art/FX gap. Future P3 additions still require their own named, composed-screen defect.

### Reference-to-runtime trace (source-checked and partially rendered; not visually accepted)

The PC interface uses original production assets and live code-drawn UI to carry the supplied references' layout and palette cues; it does not load the full reference screenshots or bake their labels/prices into art.

- World hub (`Gemini_Generated_Image_f978c5338571143f.jpeg`): original `WORLD_WILDS` / `WORLD_SETTLEMENT` scenes, live destination markers, shared resource header, and persistent navigation.
- Campaign (`image-12.png`, `image-13.png`): `CAMPAIGN_WORLDMAP_PATH` and ten biome route plates load asynchronously on first use; route nodes, progress, labels, and actions stay live.
- Deck and Card Info (`image-15.png`, `image-14.png`): code-driven leader/lineup/collection and separate skill/equipment detail areas use production card frames and portraits; the five detailed skill illustrations are also lazy-loaded.
- Summon (`image-16.png`–`image-19.png`): four banner-keyed chamber plates, a shared portal assembly with tier-specific profiles, and live pity/cost/odds UI; the decorative circle texture uses the shared lazy cache.
- Inventory, Sparring, and Market (`image-20.png`–`image-23.png`): archive, yard, and market-hall backdrops load on first use; the ledger, training stand/picker, live offers, and Relics/Tokens tabs remain state-driven.
- Shared visual language: navy/brass panels and buttons, resource chips, ivory display type, restrained teal accents, and rarity colors are implemented from production UI-kit assets plus live text.

### Direct cue-to-source audit (source comparison only)

- **Campaign, `image-13.png` → `image-12.png`:** the references establish an illustrated overview and a selected-region route with branches, progress, squad/reward summary, and a clear battle action. The four P3-aware full suites contain overview, frontier, locked-neighbor, route, event, and battle-detail states; smoke checks hotspots, stable IDs, graph edges, actions, and assets. Broad composition scans found no new clipping/overlap blocker. Fine-print legibility at target hardware/scale and whole-page acceptance remain open.
- **Deck/Card Info, `image-15.png` / `image-14.png`:** references separate leader identity, ordered eight-card lineup, collection/filter area, and card-detail hierarchy. The four P3-aware full suites include lineup, filters, detail, skill subpanel, and relic subpanel; smoke checks order, filtering, routing, and nested actions. Broad composition scans found the lineup and collection contained; detailed text and global P0 acceptance remain open.
- **Summon, `image-16.png`–`image-19.png`:** The four P3-aware full suites show all four idle chambers, odds/pool, and one reveal in all four size/motion cells; P3-01's changed Summon view is additionally recaptured in six-state targeted suites at 1920 normal and 1600 reduced. Source smokes cover live odds, pity/cost, previews, input, receipt, and reduced motion. Broad composition review confirms distinct chamber colors and portal tints, and the contact shadow/key is visible in composed P3 captures. `VIS-10` light appearance remains a separate hardware-qualified question; this is not global visual acceptance.
- **Inventory, `image-20.png`; Sparring, `image-21.png` / `image-22.png`:** The four P3-aware full suites show Inventory sparse/full/equipped states and Sparring locked/empty/drilling/ready/picker states in all four size/motion cells. Runtime smokes cover Inventory paging/equip/upgrade and Sparring input/progression. Broad composition scans found the cards, ledger and slot/modal states contained; interactive pointer/focus and global P0 acceptance remain open.
- **Market, `image-23.png`:** The four P3-aware full suites show the 4×3 grid, unique icons, Relics/Tokens, pricing, affordances, and Shop modal in all four size/motion cells. Preserve deterministic rarity/name order and authoritative values: the mixed sample reference specifies no item sequence. `VIS-08` showcase refresh/isolation and `VIS-09` title-well correction are implemented and captured; broad composition scans found no new offer-grid or modal-layout defect. Broader P0 acceptance remains open.

These checks establish source wiring, runtime interactions, and partial composed review, **not** overall reference acceptance. The supplied screenshot set remains context rather than build-provenance evidence. The initial P2 pass did not demonstrate an asset gap; P3-01 now records one specific Summon Gate contact-shadow gap and the single original procedural asset added for it. No other image/model gap is currently confirmed.

### If a screenshot proves an asset gap

1. Write the defect and intended role (e.g., “the selected-region route lacks a visible foreground landmark at 1600×900”), not just “make it prettier.”
2. Identify screen bounds, palette, focal point, intended empty space, aspect ratio, transparency/crop requirements, and asset size target.
3. Generate one standalone source asset for that role; no collages or baked text/labels/prices/buttons. Use separate options only if the requested image itself needs a user choice.
4. Inspect the source against its reference and project art direction. Reject it if it harms contrast, adds foreign text, or changes required geography/identity.
5. Process via a documented repository tool into `assets/production/`; keep source under `reference-research/` (or existing source convention), and add provenance/limitations to `ASSET_MANIFEST.md`.
6. Wire through existing lazy-load/fallback path where appropriate, preserve hit geometry, and capture the composed screen again before calling the asset done.

### Portal-specific model decision

Keep the shared detailed arch/core as the base. 3D is appropriate for physical frame silhouette, stone blocks, trim, ring meshes, crystals/anchors, and depth. Use shader/material parameters for the portal face/runes, particle systems for sparks/motes, and point lights for colored spill. Add a new tier model only when review proves one tier needs a different structural silhouette—not simply a different hue or spell effect.

## 5. Execution sequence and done definition

1. **P0 — Visual evidence (open; not visually accepted):** current-source P3-aware full suites cover all four cells: 56 frames at 1920×1080 normal (`full-1920-normal-v1`) and 1600×900 normal (`full-1600-normal-v1`), plus 55 at 1600×900 reduced (`full-1600-reduced-v1`) and 1920×1080 reduced (`full-1920-reduced-v1`). P3-01's six Summon states were separately recaptured at the baseline targets. All use custom Godot 4.7 + SwiftShader CPU Vulkan, not a target GPU or interactive desktop. Broad contact-sheet scans found no new coarse cross-page blocker; `VIS-09`, `VIS-11`, and `VIS-12` are corrected and reviewed. `VIS-10` remains unresolved pending suitable hardware, and interactive scaled-desktop/fine-copy review remains open. The reduced-motion opening is source-dispositioned at Begin (Skip is unreachable in that mode); do not fabricate a pose. Satisfy every packet exit criterion before acceptance; do not transfer routine validation to the owner.
2. **P1 — Fix global defects:** shell, text, overlays, hitbox/resolution/reduced-motion issues affecting multiple pages.
3. **P2 — Fix page defects:** progress World → Campaign → Deck → Summon → Inventory → Market/Shop → Town → Sparring → Arena/Battle/Results. Keep one page's screenshot and smoke contract together.
4. **P3 — Generate only justified assets:** use the asset gate, process, integrate, manifest, recapture.
5. **P4 — Regression and signoff:** the fresh behavioral gate is complete: all 16 `tests/*_smoke.gd` scripts and both helper probes passed individually on custom Godot 4.7 Forward+ Vulkan with SwiftShader CPU; logs are under `/tmp/deck-of-doom-p4/smoke-logs-vulkan/`. The first retry used the editor binary's dummy renderer, which does not emit `RenderingServer.frame_post_draw`; desktop smoke therefore stalled there. Re-running with the Vulkan export-template binary and the existing SwiftShader ICD completed the test successfully; this was a runner configuration issue, not a confirmed product regression. All four P3-aware size/motion cells also have capture coverage, and the 12 contact sheets covering 24 state-group composites were reviewed with no new coarse layout blocker. **P4 behavioral regression is complete; P0 visual signoff is not.** For P0 closure, finish the actual scaled-desktop pointer/focus review, disposition fine-copy legibility, compare `VIS-10` on suitable hardware, and recapture any newly confirmed defect. The reduced-motion Skip pose is not reachable by design; source verifies reduced startup goes directly to Begin. Record software-renderer limits precisely. Do not call a blocked or software-only renderer-sensitive question accepted.

**P1 execution status (15 December 2026):** the shared shell/input implementation in W1/W2/W11 has source/runtime coverage and partial composed review; no new cross-page P1 regression is confirmed. `VIS-09` is a resolved W7 page-polish defect; `VIS-10` remains a renderer-qualification question. This status does not imply visual acceptance.

**P2 execution status (15 December 2026): COMPLETE — user explicitly confirmed P2 closure.** The ordered World → Campaign → Deck → Summon → Inventory → Market/Shop → Town → Sparring → Arena/Battle/Results page-fix workstreams have scoped source changes, matching runtime assertions, and documented asset/logic decisions. P2's full baseline suites contain 56 frames at 1920×1080 normal and 55 at 1600×900 reduced; the broad sweep of all 55 reduced frames found no new page-level clipping or rail-collision issue. Reference-led W5 review resolved both the portal UV mapping/aperture issue and a reduced-motion one-shot viewport refresh defect with the existing model/shader; the full suites were recaptured and selected tier frames reviewed. `VIS-09`, `VIS-11`, and `VIS-12` are regression-asserted and corrected; `VIS-10` remains a separate, unresolved P0 hardware-renderer question. All 16 smoke scripts and both helper probes passed on the SwiftShader Vulkan build. P0 now has capture evidence across the four size/motion cells, but interactive scaled-desktop review, fine-copy disposition, and `VIS-10` hardware comparison remain open. P3 work began only after the user's P2 closure.

**P3 execution status (23 December 2026): COMPLETE — P3 is closed and retired as active work.** P3-01 is a single reference-led Summon Gate depth slice: C11 generates a subdued contact-shadow mask, native C++ `DeckLightRig` grants one bounded soft directional shadow to the gate, and the GDScript fallback mirrors those settings. The existing arch/core, shader, particles and tier plates are reused; no broad art batch or gameplay/save change was made. All 16 smoke scripts and both helper probes pass, including native and Summon UI coverage. Six-state Summon captures completed at 1920×1080 normal and 1600×900 reduced; the P3-aware full suites also cover 1600×900 normal and 1920×1080 reduced. All four idle tiers and the Verdant gate were composed-reviewed in software captures; all 12 contact sheets cover the 24 state-group composites across the four suites. Full-size Verdant Summon and Town Records frames were inspected at 1920×1080 normal and 1600×900 reduced. The expanded gap audit confirmed no second asset/FX item. No further P3 implementation is justified by current evidence. Suitable-hardware lighting/performance and interactive desktop review remain independent P0 gates; do not reopen P3 to pursue them. P0 stays open and no global visual acceptance is implied.

The UI redesign is **done** only when every critical reference cue is confirmed in a composed screenshot, the page works at the supported desktop sizes, modal/hitbox/reduced-motion checks pass, and authoritative game/save behavior remains unchanged. Until then, report per-workstream status as `source implemented`, `asset ready`, `renderer reviewed`, or `accepted`—never collapse those into one “done” label.

## 6. Current execution record (23 December 2026)

- **P0 remains OPEN — not visually accepted.** All four current-source cells have P3-aware full suites: `/tmp/deck-of-doom-p3/full-1920-normal-v1/` (56 frames; 1920×1080; normal), `/tmp/deck-of-doom-p3/full-1600-reduced-v1/` (55; 1600×900; reduced), `/tmp/deck-of-doom-p3/full-1600-normal-v1/` (56; 1600×900; normal), and `/tmp/deck-of-doom-p3/full-1920-reduced-v1/` (55; 1920×1080; reduced). All report zero harness failures, commit field `966289a19b0a38fe411dc386d138201c9ef6f103`, and input digest `e93860bb0a085320318ccebc50000421604aa570553f73c42ffc6a2defdbc6a1`; all use custom Godot 4.7 + headless display + Forward+ Vulkan + SwiftShader CPU. The earlier P2 baseline runs and digest `b28bf7007a2c973dfdde580227db7349728ef2bb9d7136bcb80da0556e230a33` remain historical pre-P3-01 provenance. P3-01 Summon states were also targeted-recaptured at both baseline targets. All 12 contact sheets covering 24 state-group composites were reviewed; no new coarse layout/clipping blocker was identified. This is composed-image evidence, not physical-GPU or interactive-desktop sign-off.
- **Visual dispositions:** `VIS-08` is fixed and post-fix captured; `VIS-09` is fixed, regression-asserted, and reviewed in the four P3-aware full captures; `VIS-10` remains a provisional S2 Records/Arena brightness observation and is unresolved pending a suitable hardware renderer; `VIS-11` is fixed, regression-asserted, and reviewed in Town/Arena frames across the four capture cells; `VIS-12` is fixed, regression-asserted, and reviewed in Summon tiers, with P3-01's new grounding also composed-reviewed. `VIS-01` was not reproduced as a second-room draw; `VIS-02` was not reproduced in the current build; `VIS-03`'s 2D icon assets are present and the separate 3D showcase issue is `VIS-08`; `VIS-04` is composition-reviewed across all four capture cells; `VIS-05` is captured after the reflow across the matrix; `VIS-06` is intentional; `VIS-07` is reviewed on selected shell/overlay frames. None of these per-cue observations accepts a whole page or closes P0.
- **Cross-page coverage:** the four P3-aware full suites cover World/opening, Campaign, Deck, all Summon tiers, Inventory, Market/Shop, Town/Arena, Sparring, Battle/results, More/Audio, guide, and retreat. P3-01's six Summon states are also recaptured at the baseline targets. Broad composition review covers all four P3-aware suites. W11 behavior/input still relies on source/runtime tests; stills do not prove hit routing or modal behavior. See the packet's state table for exact remaining gaps.
- **Remaining matrix/review gaps:** all four size/motion cells have composed capture evidence, and the broad review of all four P3-aware full suites found no new coarse layout/clip blocker. The 1600 normal run includes the opening Skip pose; both reduced runs begin directly at Begin because `_start_opening_intro()` advances beyond the Skip interval and the draw path only shows Skip before it. A reduced-motion Skip image is therefore not a reachable state and is not fabricated. Pointer/focus behavior at an actual scaled interactive desktop remains test-only, fine-copy legibility is not globally signed off, and `VIS-10` still lacks a suitable hardware-renderer comparison. These gates remain open; captures and smoke tests are not implicit acceptance.
- **P4 runtime and transaction evidence (fresh run):** all 16 `tests/*_smoke.gd` scripts and both helper probes (`tests/pass8_battle_fx_probe.gd`, `tests/pass9_deck_probe.gd`) exited 0 individually on custom Godot 4.7 Forward+ Vulkan using SwiftShader CPU. Logs are under `/tmp/deck-of-doom-p4/smoke-logs-vulkan/`. This includes desktop, Campaign, Market/Shop transactions, Summon UI/transactions, Sparring, Arena, Battle/presentation, rewards, saves, native effects, and dungeon flows; no concrete P4 regression was confirmed. The initial dummy-renderer editor invocation stalled at `RenderingServer.frame_post_draw`; the correctly configured Vulkan template run completed `desktop_smoke` and the entire suite. A packaged/exported release suite has not been run. Runtime assertions cover authoritative state, input geometry, affordability, save rollback, and reduced-motion contracts, but do not replace visual review. Some tests emit exit-time ObjectDB leak warnings; all fresh test exit statuses were zero.
- **Renderer/performance boundary:** the host has no interactive display or physical GPU; the screenshot harness uses headless display + Vulkan Forward+ + SwiftShader CPU. An earlier dummy `--write-movie` route crashed before producing a frame, but that does not block the separate working screenshot path. W12's startup/resource numbers are headless measurements under the conditions recorded above, not GPU/render timing or a controlled hardware benchmark.
- **Scope:** P3-01 added only the documented original Summon contact-shadow mask and bounded gate shadow; the expanded visual audit confirmed no second image/model/VFX gap, and no authoritative economy/game-rule change was made. The Market material-refresh and isolated-world correction is presentation/rendering code; its smoke and post-fix captures are documented under W7 and `VIS-08`.

The next P0 acceptance pass is to complete the actual scaled-desktop pointer/focus review and fine-copy disposition, compare `VIS-10` on a suitable renderer, and finish the packet's behavior/review trace. Capture evidence now spans the four size/motion cells; the 1600 normal suite includes Skip, while reduced motion deliberately starts at Begin, making a reduced-mode Skip pose inapplicable. The broad composition review of all four P3-aware full suites is complete; `VIS-09`, `VIS-11`, and `VIS-12` are already corrected and recaptured. If no suitable renderer or authorized exception is available for `VIS-10`, keep P0 open. No next P0 review date is scheduled; it depends on access to a suitable hardware renderer and an interactive scaled-desktop session. Until every P0 gate is met, the redesign remains **in progress / not globally visually approved**.
