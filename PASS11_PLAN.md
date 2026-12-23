# Pass 11 implementation plan — campaign-map study follow-through

**Current branch:** `arena/686a1a4d-deck-of-doom` · **Study:** [`reference-research/PASS11_REFERENCE_TO_IMPLEMENTATION_STUDY.md`](reference-research/PASS11_REFERENCE_TO_IMPLEMENTATION_STUDY.md)

## Goal

Finish the campaign-map redesign already on this branch by verifying the current implementation in a real Godot 4.7 renderer, then remove avoidable drift between authored progression and visual routes, and finally evaluate encounter pacing. Preserve the existing 100-stage stable-ID campaign, legacy progress compatibility, transaction protections, original illustrated atlas, no-persistent-Campaign navigation decision and established PC-first scope. This is a staged plan, not permission to redo the map or add a speculative rules/art feature.

## Guardrails

1. **Study before alteration:** `game-ref` remains read-only and is a comparison source, not an asset source. Its Unity declarations/stubs and partial ISIL do not prove full runtime behavior, star formula, thresholds, UI layout or reward logic.
2. **Preserve the current branch:** keep its existing uncommitted and staged changes, 100 stage IDs, the 40-ID legacy migration, the world-map asset, save version, transaction rollback, and existing smoke-test contract. Do not reset, stage unrelated work, or overwrite the current files wholesale.
3. **No speculative visual/feature additions:** no new image, icon, persistent Campaign tab, per-biome art pack, mobile retrofit, reference banner, or guessed reference rule. A focused original accent is considered only if P0 records a specific visual failure.
4. **Rules first, layout second:** unlock semantics are game-state data; map positions and hot regions are presentation data. Screen geometry must never become the source of truth for progression.
5. **Keep claims honest:** run only Godot 4.7 for requested engine validation; distinguish a headless smoke pass from a real-renderer/window/interaction review. Never mark P0 complete if Godot or an actual display renderer remains unavailable.

## P0 — rendered campaign QA (blocking)

**Status:** not verified. The workspace note reports Godot unavailable on PATH. Current `desktop_smoke.gd` and `campaign_flow_smoke.gd` exercise handlers/state under smoke tests but are not visual acceptance.

### Procedure

- Obtain/use a real Godot **4.7** executable with a working graphics/display backend; do not substitute earlier cached 4.2 results or the prior rendererless custom build.
- Launch the current project at 1920×1080 and at a smaller 16:9 PC resolution. Inspect overview, entry/exit of the zoom transition, all biome-detail regions, representative sealed/available/cleared/boss nodes, battle detail, event choice modal and back/navigation behavior.
- Capture screenshots or a short screen recording in the local review workflow; do not commit review images unless the repository requests them.
- Inspect map-source crop and silhouette recognition; hotspot-to-art alignment; title/progress; hover/focus; route/labels at open and narrow window sizes; HUD/nav/modal exclusion; cursor mapping during animation; reduced-motion path; lock, clear and optional-route distinction; transition interruption and Escape/back behavior.
- If pixel-level or accessibility issues are found, record the smallest concrete corrections. Prefer fixing geometry, contrast, font scale or focus feedback to adding art.

### Acceptance checklist

- [ ] The redesign stays within its existing criteria: no persistent Campaign navigation item; clickable illustrated biome regions; a hover border/glow; zoom into each route; and unchanged campaign progression/legacy save data.
- [ ] Overview atlas covers the designed region without blank bands, distortion or an obstructive crop.
- [ ] Ten visually differentiated hotspots match their displayed labels; no HUD/nav/title region intercepts map clicks.
- [ ] Hover and keyboard focus (if supported) provide visible non-color-only feedback.
- [ ] Open/close zoom reaches the correct biome and can be interrupted or safely completed without a stuck interaction state.
- [ ] Every stage route, status and required action is legible and hit-testable at both tested sizes.
- [ ] Optional, locked, available, cleared and guardian states are understandable without relying solely on color.
- [ ] Event/battle/detail/navigation interactions remain inside the viewport and avoid the bottom bar.
- [ ] Reduced motion still provides coherent selected-biome feedback without large camera travel.
- [ ] Save/reward transaction smoke checks still pass after any presentation-only fix.

**Stop condition:** if Godot 4.7 with a real renderer is unavailable, leave P0 explicitly blocked; do not claim graphical quality and do not invent code fixes to compensate for an unseen rendering problem.

## P1 — unify campaign semantics and visual graph

Begin only after P0's screenshot/review notes exist. First map the existing definitions and helper call sites; then choose the smallest maintainable refactor. Do not change game semantics while consolidating data.

### Candidate structure

- Keep 100 stable stage records in their existing migration-safe order unless an independently justified migration is designed.
- Add a single explicit edge list keyed by stable stage IDs (or indexed once and validated back to IDs) for progression links.
- Define per-biome visual layout using biome ID plus either an explicit point array or an explicitly shared route-template reference. Preserve the existing route template if P0 shows it fits; use distinct authored point lists only when visual review requires them.
- Derive visual lines from graph edges; derive frontier/next-stage action from game-state unlock/completion rules; validate these projections against each other. Do not use region polygons or route coordinates in unlock decisions.
- Make hotspot polygons, route points and biome title/position data identify the biome explicitly rather than relying only on list-index coincidence. Validate all polygon and layout points remain in their authored source-map bounds.
- Preserve event/rest/cache/battle resolution and existing reward/save rollback boundaries unchanged in this pass.

### Tests and acceptance

- [ ] 100 unique stable IDs; exactly 10 ordered nodes in each of the ten biomes; one guardian at the intended end of each biome.
- [ ] Every stage is reachable under its explicit prerequisites; all prerequisites reference valid earlier/intentional nodes; no accidental cycles or orphan route links.
- [ ] Both opening routes remain valid choices; finishing one opens the shared main road; the remaining route remains optional after the guardian.
- [ ] Each guardian advances to the correct biome; final guardian produces campaign completion.
- [ ] Every drawn route segment maps to an intended progression edge; each progression edge is either rendered or explicitly documented as intentionally hidden.
- [ ] Displayed frontier/entry options agree with `campaign_stage_unlocked`, optional-route and completion APIs.
- [ ] All ten biome layouts are in-bounds and correctly keyed; if one shared layout is intentional, test/document that contract.
- [ ] After P0 validates the actual screen, update `rules/CAMPAIGN_MAP.md` and the “Connected campaign map and field guide” passage in `GAME_RULES.md`: replace the stale scroll-road/old-atlas presentation description with the verified overview/zoom flow, while preserving all still-valid graph, reward, migration and save rules. Do not update authoritative presentation claims from source-only or headless evidence.
- [ ] Historical 40-ID save fixtures migrate with their clears/stars unchanged; no save-version bump if serialized fields/meaning remain unchanged.
- [ ] Existing campaign, desktop, save-integrity and reward-transaction tests pass on Godot 4.7.

## P2 — authored battle and pacing review

Run this only after P1 or in a separate, reviewable follow-up. Current campaign has 79 battle/elite/boss encounters and 21 non-battle nodes; enemy helper accepts three combat kinds but currently reuses a generic portrait identifier and mostly formulaic naming.

### Procedure

- Create reproducible test profiles for mixed, melee-heavy and ranged-heavy eight-unit decks; record equipment/upgrade level and random seed.
- Play, do not just simulate helper calls: first battle, a mid-route battle/elite, one event-to-battle transition, the tenth-node guardian, and representative later-biome encounter. Include at least three biomes with different themes.
- Record encounter rounds, field/reserve replacements, hero and unit losses, statuses, player choice points, result stars, first-clear/replay reward and save-failure outcomes.
- Review the sequence of battle/elite/event/rest/cache/boss nodes for pacing. Inspect composition and element repetition before changing enemy stats.
- If a real deficiency is found, add original, data-driven enemy group profiles or one bounded original mechanic that uses already-supported GDScript rules. Do not add reference mechanics based on guessed declarations; do not reuse portrait art; do not balance only by increasing HP/Strength.
- Preserve reward invariants: optional and event nodes cannot be farmed, replay payouts remain intentional, and failure to save cannot consume a clear or pay twice.

### Acceptance

- [ ] Starter route is finishable by all three profiles across a documented seed set, without relying on a single lucky outcome.
- [ ] Later biome/elite/guardian fights ask for distinct tactics and are not solely a larger-number check.
- [ ] One-, two- and three-star conditions are understandable and measurable from actual UI.
- [ ] Non-battle rewards are clear, once-only and save-failure safe.
- [ ] Encounter changes have focused balance tests plus full campaign-flow/reward/save-regression tests.

## P3 — input and resize/accessibility pass

- Verify mouse, keyboard, visible focus, activation and back behavior for atlas, zoom, node selection, modal and stage entry.
- Verify focus order and that locked nodes communicate why they are unavailable without misleading click affordance.
- Check reduced motion, non-color status cues, contrast, font size, window resize and minimum supported 16:9 size. Treat phone layout as a separate future design task.

**Acceptance:** all critical map navigation is discoverable; no transition traps interaction; important statuses use more than hue; navigation does not obscure or overlap route content; PC resizing preserves the map/navigation contract.

## Work log template

For every follow-up implementation, append date, Godot build/device/renderer and screen sizes; reference each screenshot by workspace path; list changed code/data, tests and exact commands/results; record open visual/gameplay failures. If no renderer was used, write **“headless only; visual acceptance not performed.”** Keep unrelated branch changes out of the log.
