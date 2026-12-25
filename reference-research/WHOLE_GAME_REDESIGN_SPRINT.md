# Deck of Doom — whole-game UI redesign sprint

**Purpose:** turn the existing dark-fantasy art and playable systems into a clearer, more actionable desktop game experience. This is a presentation and navigation pass; game rules, save data, odds, prices, and progression remain owned by `game_state.gd` and `battle.gd`.

## Research translated into decisions

- [Deckbuilder UI design practices](https://www.gunslingersrevenge.com/posts/development/deckbuilder-ui-design-best-practices.html) emphasize a visible decision hierarchy, readable card information, immediate action feedback, consistent icon meaning, and support for more than one input method. Apply that to the order of information and control priority—not by copying another game's art.
- The [Gambit card-battler case study](https://www.joliver.me/gambit) describes how symmetrical player/opponent presentation helped players identify sides, and how staged combat cues gave players more time to understand results. Our game is turn-based, so adopt clear side identity and cause → result cues without importing its real-time lane rules.
- [Godot's keyboard/controller navigation guidance](https://docs.godotengine.org/en/stable/tutorials/ui/gui_navigation.html) recommends an explicit focus path rather than relying on guessed movement. The custom-drawn desktop shell uses matching hit/focus rectangles and visible focus outlines for this pass.

## Product rules for this redesign

1. **Always answer “where am I, what can I do next, and what will it cost/reward?”** Use live project state; never invent a quest, reward, timer, or availability.
2. **One clear primary action per decision surface.** Secondary choices stay visible but quieter.
3. **Communicate status redundantly.** Do not rely on color alone; pair status with readable words/icons.
4. **Keep mouse and keyboard paths equivalent.** A visible primary action must have a real hit target and a keyboard route.
5. **Preserve cause and effect.** Spending, battle results, and progression continue through the authoritative state/transaction methods; redesign code only draws and routes to those methods.
6. **Atmosphere serves comprehension.** Keep the painterly world and rarity color, but reserve motion/high contrast for the next useful action or urgent combat feedback.

## Current screen map

- **World → Campaign → Battle → Result → return** is the primary play loop.
- **Deck** prepares the eight-unit formation; **Summon** recruits from the existing token banners; **Market/Shop** handles existing offers; **Artifacts** equips existing relics.
- **Dungeons, Arena, Town, and Sparring** remain separate playable routes where implemented.
- Treasure Tower, Quests, Guild, and Alchemist are not implemented routes in the current desktop build. World-map labels must say so rather than implying that those systems are ready.

## Execution plan

### Pass 1 — Command center and navigation (implemented in this branch)

- Replace the World screen's map-only dead air with a state-derived field briefing for the next unlocked campaign node: biome, route, node kind, subtitle, first-clear bounty when applicable, formation readiness, and campaign progress.
- Route the primary action to Campaign when the eight-unit formation is ready, or to Deck when it is incomplete.
- Make the primary action reachable by click, Enter, and the shell's explicit Tab/Shift-Tab focus sequence.
- Mark currently unimplemented World destinations “COMING SOON” while leaving their explanatory destination screens reachable.
- Replace the shell's repeated Campaign meter with active context for formation readiness, dungeon rooms, battle encounter, and the relevant mode on other screens.

### Pass 2 — Campaign and preparation

- Refine route overview and stage briefing so node state, encounter type, enemy lineup, formation readiness, and first-clear reward read in one scan.
- Keep locked-route explanations, event choices, and the deck-edit escape path distinct from the battle-start action.
- Review the 8-unit formation editor and artifact loadout as one preparation workflow. The count difference is reconciled without changing paging: 73 total artifacts = 70 priced Market offers + 3 zero-price starter relics. The Market now labels its priced list `RELICS FOR SALE` / `MARKET STOCK` and explains that starter relics are already in Inventory. Do not change paging or inventory semantics without a separate review.
- **Verified incremental changes in this branch, not completion of Pass 2:** Campaign battle details show live formation readiness; the battle CTA routes an incomplete formation to Deck. Deck offers `EQUIP RELICS · E` (also `E` on the keyboard), opening Artifacts on the first formation member; the inventory context labels formation members, the fixed leader, and owned units outside the formation. Artifacts has an explicit `F` loadout-focus mode with visible focus, Tab/arrow traversal, and Enter/Space activation for card selection, eligible Equip/Unequip and Upgrade actions, and available paging. Deck now has a separate `F` focus mode spanning formation cards, visible collection cards, filters, available collection paging, and the Artifacts/Campaign routes; activation reuses existing click handlers, and closing keyboard-opened card details restores the originating Deck target. Controller buttons, D-pad, left stick, and shoulder Tab navigation route through those same keyboard paths. Regression coverage exercises traversal, filters, paging, both view routes, detail return focus, stick deadzone/repeat and A/B/X/Y activation. The desktop smoke test also traverses to a second formation member, exercises Equip/Upgrade, and restores the isolated save fixture. These routes do not change campaign, battle, equipment, or ownership rules. After reviewing the reference's three prominent cards alongside its `PAGE 1 / 6` label, the user selected a compact 3×4 (12 relics/page) grid. The live 73-item inventory now paginates to 7 pages; the 70 priced Market relics alone still correspond to six pages, with three starter relics remaining in Inventory. No ownership or relic data changed. `desktop_smoke` checks all 12 card bounds/content/action regions, the twelfth-card Equip hit target, 70/73 page counts, final-page completeness, keyboard paging, and save-fixture restoration. The compact cards now use larger 10-design-pixel rarity stars and concise per-card set-progress labels; smoke checks every set label fits at a 9-pixel design-size floor. The earlier `DisplayServer` capture failure was an invocation-environment issue: with the local SwiftShader loader configured and without the unsupported `--path` override, a focused six-state Inventory suite rendered in all four 1600×900/1920×1080 normal/reduced-motion cells (24 frames total, zero harness failures) under `/tmp/deck-of-doom-artifact-density-20261215/`. The full and twelfth-card-focus states were reviewed at both sizes; no broad card, ledger, footer, or focus-target clipping was observed. All 19 runnable smoke/probe scripts pass after the copy/rarity refinement. This software-rendered composition review does not close actual interactive formation-to-loadout/scaled-desktop review, page-wide fine-copy sign-off, Summon sign-off, or suitable target-hardware review; this runner has no window-system session or physical GPU.


### Pass 3 — Summon, Market, and reward clarity

- Review banner rarity/guarantee, pity progress, pull cost, remaining token balance, and receipt as a single decision/result loop.
- Distinguish a token pull from a coin purchase in the Market and Shop; show insufficiency and the missing amount before activation.
- **Verified incremental changes in this branch, not completion of Pass 3:** priced relics, token packs, weekly bundles, and supply crates surface the live coin shortfall, with singular/plural copy. The committed Summon receipt now also shows post-rite pity, pulls remaining to the banner's guaranteed tier, and new-versus-duplicate counts; regression expectations are derived from the authoritative saved state/receipt. The idle rite has an explicit `F` focus mode with arrow/Tab movement and Enter/Space activation for banners, one-/ten-pulls, and the live pool; a visible 12 px hint and matching focus outline accompany it. Controller `X` enters/exits focus, `A` activates, and D-pad/left-stick navigation uses the same input path. Pull activation still goes through the existing funds/transaction path. A focused 1600×900 normal-motion headless review now covers all four banners, the drop-rate/pool modal, and the committed single-pull receipt; it found and fixed the clipped `Obsidian Panther` preview caption. 1920×1080/reduced-motion and interactive/device review remain open.
- Do not alter drop rates, economy, inventory ownership, or save transactions as a visual-only task.

### Pass 4 — Battle and results

- Strengthen team-side identity, selected attacker/target, legal target feedback, damage/status result readability, and reward-to-return flow.
- **Verified incremental change in this branch, not completion of Pass 4:** Battle has an explicit `B` keyboard-focus mode with arrows/Tab movement, Enter/Space activation, Backspace to change the readied attacker, a visible focus outline, and legal-target emphasis. Controller `Y` enters/exits that focus, `A` activates, and D-pad/left-stick movement follows the same keyboard route; controller `B` remains Back/retreat. Empty field slots no longer use the pointing-hand cursor. Result copy distinguishes a saved Campaign reward from a retryable no-reward loss and names the Dungeon/Arena route. The Field Guide now spaces its ten rules so the final rule clears the two-line navigation legend; a smoke assertion protects that layout, and a fresh SwiftShader capture confirms the visual gap. Static 1600×900 captures for attacker/target focus, victory/defeat, reward-save pending, and Field Guide layout have been reviewed; physical input and interactive review remain pending.
- Respect reduced motion and keep persistent card stats legible beneath transient effects.
- No new combat rules or balance changes in a UI pass.

### Pass 5 — Whole-game QA and acceptance

- Review every screen at 1920×1080 and 1600×900, normal and reduced motion; exercise mouse and keyboard interactions rather than relying only on screenshots.
- Re-run focused smoke tests and the complete smoke/probe suite after changes.
- Treat software-rendered captures as regression evidence only. They do not close page-wide fine-copy review, interactive scaled-desktop review, suitable-hardware `VIS-10`, or explicit Summon visual sign-off. The Inventory density decision is now the selected 12/page layout with a current four-cell focused capture; 73 owned relics occupy 7 pages, while the 70 priced Market relics occupy 6, without changing ownership data.

## Pass 1 implementation/evidence

- Runtime implementation: `scripts/desktop.gd` (World field briefing, active shell context, unavailable destination labels, keyboard action/focus).
- Regression coverage: `tests/desktop_smoke.gd` checks live stage derivation, readiness routing, availability labeling, context values, click activation, and keyboard focus.
- Full automated render runs: 1600×900 normal (58 frames) and reduced motion (57); 1920×1080 normal (58) and reduced motion (57). Every run reported zero harness failures. Latest Market/Shop copy was then re-captured in focused five-frame suites at both resolutions and both motion settings, also with zero harness failures.
- Capture outputs and logs are under `/tmp/deck-of-doom-whole-game-redesign-review-20261215/`; focused current Market/Shop captures are in `market-copy-review/{1600x900,1920x1080}/{normal,reduced}/`. These are software Vulkan/SwiftShader regression artifacts, not a global visual acceptance claim.

## Current regression status

- All 19 runnable smoke/probe scripts in `tests/` pass after the current edits on the custom Godot 4.7 headless runner; the latest full run logs are in `/tmp/deck-of-doom-inventory-density-tests-20261215/`. Desktop coverage includes focus traversal and activation for formation/collection cards, filters, pagers and view routes; return focus after keyboard-opened lineup and collection details; and synthetic joypad button, D-pad, left-stick deadzone/repeat, and shoulder navigation. Existing coverage still checks the Deck-to-Artifacts loadout, Summon receipt/idle focus, Battle keyboard transaction and result copy. The desktop pixel-signature assertion remains intentionally skipped because headless mode does not emit `frame_post_draw`; some scripts still report ObjectDB/resource cleanup warnings while exiting successfully.
- The current Inventory capture set at `/tmp/deck-of-doom-artifact-density-20261215/` contains six states per size/motion cell (24 total), including sparse/full ownership, twelfth-card Equip focus, equipped set progress, unequipped, and final-page states. All four 1600×900/1920×1080 normal/reduced runs report zero harness failures; the rendered images were composition-reviewed. These SwiftShader CPU captures do not replace actual scaled-desktop pointer/focus, physical-controller, or target-GPU acceptance.
- The current code adds no changes to combat, summon, economy, save, ownership, or progression authority. The Battle/Summon UI assertions derive from live state and committed receipts. Synthetic joypad smoke events validate routing but are not a substitute for testing a physical controller.
- Fresh software Vulkan/SwiftShader captures were generated at 1600×900 and 1920×1080 in both normal and reduced-motion settings. Each Deck run contains 11 screenshots, including focus-outlined formation, collection, filter, pager, and Artifacts-route targets; visual review confirms the outline maps to each requested target. A full 1600×900 normal-motion suite capture also completed (67 screenshots). The capture probes reported zero failures. These are headless software-rendered images, not interactive review or physical-controller/target-hardware sign-off; scaled-desktop review and target-hardware visual/accessibility acceptance remain open.

**Status:** Pass 1 and the listed Campaign/Market/Deck/Summon/Battle clarity increments are implemented and smoke-tested. Passes 2–5 remain active work; the whole-game redesign is not complete or globally accepted.
