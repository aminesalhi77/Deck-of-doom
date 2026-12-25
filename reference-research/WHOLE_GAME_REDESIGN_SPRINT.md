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
- **Verified incremental changes in this branch, not completion of Pass 2:** Campaign battle details show live formation readiness; the battle CTA routes an incomplete formation to Deck. Deck offers `EQUIP RELICS · E` (also `E` on the keyboard), opening Artifacts on the first formation member; the inventory context labels formation members, the fixed leader, and owned units outside the formation. Artifacts now has an explicit `F` loadout-focus mode with visible focus, Tab/arrow traversal, and Enter/Space activation for card selection, eligible Equip/Unequip and Upgrade actions, and available paging. The desktop smoke test traverses to a second formation member, exercises Equip/Upgrade, and restores the isolated save fixture. These routes do not change campaign, battle, equipment, or ownership rules. Full formation-editor/loadout review remains open.

### Pass 3 — Summon, Market, and reward clarity

- Review banner rarity/guarantee, pity progress, pull cost, remaining token balance, and receipt as a single decision/result loop.
- Distinguish a token pull from a coin purchase in the Market and Shop; show insufficiency and the missing amount before activation.
- **Verified incremental changes in this branch, not completion of Pass 3:** priced relics, token packs, weekly bundles, and supply crates surface the live coin shortfall, with singular/plural copy. The committed Summon receipt now also shows post-rite pity, pulls remaining to the banner's guaranteed tier, and new-versus-duplicate counts; regression expectations are derived from the authoritative saved state/receipt. The idle rite now has an explicit `F` focus mode with arrow/Tab movement and Enter/Space activation for banners, one-/ten-pulls, and the live pool; a visible 12 px hint and matching focus outline accompany it. Pull activation still goes through the existing funds/transaction path. The banner-decision and reveal presentation still needs a full review.
- Do not alter drop rates, economy, inventory ownership, or save transactions as a visual-only task.

### Pass 4 — Battle and results

- Strengthen team-side identity, selected attacker/target, legal target feedback, damage/status result readability, and reward-to-return flow.
- **Verified incremental change in this branch, not completion of Pass 4:** Battle now has an explicit `B` keyboard-focus mode with arrows/Tab movement, Enter/Space activation, Backspace to change the readied attacker, a visible focus outline, and legal-target emphasis. Empty field slots no longer use the pointing-hand cursor. Result copy distinguishes a saved Campaign reward from a retryable no-reward loss and names the Dungeon/Arena route. Smoke coverage passes for the keyboard transaction, instruction fit, and outcome copy; new rendered captures and interactive review are still pending.
- Respect reduced motion and keep persistent card stats legible beneath transient effects.
- No new combat rules or balance changes in a UI pass.

### Pass 5 — Whole-game QA and acceptance

- Review every screen at 1920×1080 and 1600×900, normal and reduced motion; exercise mouse and keyboard interactions rather than relying only on screenshots.
- Re-run focused smoke tests and the complete smoke/probe suite after changes.
- Treat software-rendered captures as regression evidence only. They do not close page-wide fine-copy review, interactive scaled-desktop review, suitable-hardware `VIS-10`, Summon sign-off, or Inventory parity.

## Pass 1 implementation/evidence

- Runtime implementation: `scripts/desktop.gd` (World field briefing, active shell context, unavailable destination labels, keyboard action/focus).
- Regression coverage: `tests/desktop_smoke.gd` checks live stage derivation, readiness routing, availability labeling, context values, click activation, and keyboard focus.
- Full automated render runs: 1600×900 normal (58 frames) and reduced motion (57); 1920×1080 normal (58) and reduced motion (57). Every run reported zero harness failures. Latest Market/Shop copy was then re-captured in focused five-frame suites at both resolutions and both motion settings, also with zero harness failures.
- Capture outputs and logs are under `/tmp/deck-of-doom-whole-game-redesign-review-20261215/`; focused current Market/Shop captures are in `market-copy-review/{1600x900,1920x1080}/{normal,reduced}/`. These are software Vulkan/SwiftShader regression artifacts, not a global visual acceptance claim.

## Current regression status

- All 19 runnable smoke/probe scripts in `tests/` pass after the current edits on the custom Godot 4.7 headless runner, including the Deck-to-Artifacts route/context labels and keyboard Equip/Upgrade/paging path, Summon receipt and idle-focus flow, Battle keyboard flow, instruction fit, and result copy. The desktop pixel-signature assertion remains intentionally skipped because headless mode does not emit `frame_post_draw`; some scripts still report existing ObjectDB/resource cleanup warnings while exiting successfully.
- The current code adds no changes to combat, summon, economy, save, ownership, or progression authority. The Battle/Summon UI assertions derive from live state and committed receipts.
- Earlier software Vulkan/SwiftShader captures remain available at both output sizes and motion settings, but no fresh composed-render capture was generated for this newest keyboard/Summon/result increment. Interactive scaled-desktop review and target-hardware visual/accessibility sign-off remain open; automated tests and prior captures do not establish whole-game acceptance.

**Status:** Pass 1 and the listed Campaign/Market/Deck/Summon/Battle clarity increments are implemented and smoke-tested. Passes 2–5 remain active work; the whole-game redesign is not complete or globally accepted.
