# Deck, Summoning and Market — implementation design (PC)

Status: **historical design record with superseded sections**; do not treat every value below as the current desktop specification. Sections 1–3 document an earlier coin-pull/three-relic prototype; the active desktop calls `game_state.summon_on_banner()` for token-paid banners and the current Market includes relic and token routes. The separate coin-based `summon()` API remains in `game_state.gd` but is not used by the desktop. Current banner names/costs/pity are in `scripts/game_state.gd`; `README.md`/`GAME_RULES.md` summarize the live route and known gaps. Source review found that `_roll_banner_batch()` advances pity and RNG before `_commit_banner_batch()` takes its snapshot, so failed banner saves restore currency, ownership and receipt state but not the pre-roll pity/RNG state. The existing failed-save assertion covers legacy `summon()`, not `summon_on_banner()`; this economy path is unchanged in the presentation pass. The PASS10 C1 hero-only banner and selectable owned heroes are not implemented (the active Violet banner still rolls units). The “11/11 suites” count below is historical. All numeric choices in this notebook are **original project values**, not Black Deck facts; visual and balance verification remain open.

## 1. Design goals for this pass

1. **Real systems, not mock screens.** Deck, Summon and Market screens each drive persistent state through the same rollback-capable save path used by deck edits and rewards.
2. **One connected loop.** Battle earns coins → Market/Summon spend coins → new units and artifacts feed the Deck → stronger lineups clear the campaign. The Deck screen shows sealed units, so the missing-collection gap points directly at the Summon screen.
3. **Commit before reveal.** A summon's debit, rolls, grants and save all complete before any animation starts. Animation can only present a receipt; it can never change or repeat a result.
4. **Original assets, individually produced.** Backdrops, rune circle, artifact icons and VFX sprites are generated one at a time; frames, icons and buttons reuse the existing approved-style sets. No portraits — empty frames remain, per standing instruction.
5. **Honest limits.** Rates are shown from the same weights the roller uses. Nothing is claimed as balanced or visually approved until a human sees it rendered.

## 2. Save format v3 → v4

| Field | Meaning | Default for migrated v3 saves |
|---|---|---|
| `owned` | unit IDs the player owns | the ten starter units |
| `artifacts_owned` | artifact IDs owned | the three starter artifacts |
| `summon_count` | lifetime summons (drives history IDs) | 0 |
| `summon_history` | last 12 committed receipts | `[]` |

- Loader accepts versions ≤ 4; version > 4 still blocks writes (existing protection). v3 files load with defaults above and upgrade silently on next save.
- Every new field is validated on load (known IDs only, deduplicated, clamped). Unknown/corrupt fields fall back to defaults rather than crashing.
- All mutations keep the established pattern: snapshot → mutate → `save()` → rollback on failure.

## 3. Summon system (`game_state.gd`)

### Pool and rates (disclosed in the UI)

- Pool = 10 starters + 6 new original units (constructs, beasts, undead, imps — non-human diversity preserved). New units are **summon-only** and start sealed.
- Roll order: rarity first with integer weights per 100, then uniform pick among pool units of that rarity.

| Rarity | Weight | Units in pool |
|---|---|---|
| common | 55 | 4 starters |
| uncommon | 27 | 3 starters + 2 new |
| rare | 12 | 3 starters + 1 new |
| epic | 4 | 1 new |
| legendary | 2 | 2 new |

- Prices: **100 coins** single, **900 coins** ten (a 10-coin discount over ten singles).
- Guarantee: a ten-pull always contains at least one **rare or better**. If all ten rolls are common/uncommon, the last roll is re-rolled from the rare+ sub-pool (weights 12/4/2). This is an explicit per-batch rule — no hidden cross-pull pity counter, and the UI says so.
- Duplicates: a rolled unit you already own is not re-granted; it refunds **25 coins**. History records `dupe: true`.
- RNG: seeded `RandomNumberGenerator` on the state object; tests set the seed. Offline deterministic, not a security mechanism (stated in docs).

### Transaction seams (for tests)

```
summon(count) -> {ok, receipt|error}
  ├─ validate: count ∈ {1,10}, coins ≥ price, pool valid, save not blocked
  ├─ _roll_batch(count) -> Array[results]        # pure roll + guarantee
  ├─ _commit_batch(count, price, results) -> receipt|error
  │    snapshot → refunds/grants → counters/history → save() → rollback on fail
  └─ receipt: {seq, count, price, results:[{id, rarity, dupe}]}
```

UI receives the receipt only after commit succeeds; reveal plays from the receipt. Double-clicks are blocked by the reveal phase, and even a stray second call would be a second legitimate operation (own debit), never a duplicate grant of the first.

## 4. Market system

Three new artifacts, sold once each, in addition to the three starters:

| Artifact | Effect | Price |
|---|---|---|
| Ember Idol | +2 base Strength (+1/level) | 180 |
| Tide Charm | +8% base Strength (+5%/level) | 320 |
| Grave Bell | +4 base Strength (+1/level) | 480 |

`purchase_artifact(id)` validates existence, `price > 0`, not already owned, and funds; then snapshot → grant → save → rollback. Starter artifacts have `price = 0` and are never sold.

**Market screen (pass-11 B, Black Deck `MarketWindow`/`MarketSlotElement` concept, our style):** the screen is a two-tab strip — **RELICS** (default) and **TOKENS** — on the standard section header (title, subtitle, currency line). Relics render as a **4 × 3 grid of 12 slots per page** (slot 372 × 156: rarity strip with tier colour + rarity + set label, 3D showcase or icon tile, name, effect line, price icon/number, `BUY` button — owned slots show `IN COLLECTION` and a disabled `OWNED`); 70 relics → **6 pages** with `‹`/`›` pagination, a `PAGE x / y` counter and a `N RELICS · N OWNED` tally, plus a purchase FX burst anchored to the bought slot. The **TOKENS** tab shows the two `TOKEN_PACKS` as big crate cards (pack label, teal token count, price, `BUY TOKENS`) beside a **VISIT THE SHOP** door card that opens the store modal. Hover brightens tab borders; `_is_interactive` and the click router were rebuilt against the new rects (the old y790 pack/store click targets were removed with the layout).

**Sparring pit UI (pass-11 B, Black Deck `SparringPitWindow` + `UpgradeSlotPopUp` concept):** the six drill slots keep their mechanics (`unlock_sparring` / `start_training` / `claim_training`) but each slot card is now a *detail trigger* — locked stands show the price for the next slot (chain-gated ones say “open the previous slot first”), empty stands offer assignment, and assigned units show a **portrait thumbnail in deck-card language** (art + rarity frame), level/strength, and either the drill bar with seconds left or a `DRILL COMPLETE` line, all framed by the unit's rarity colour. Clicking a slot opens the **slot info popup** (800 × 550, veil, × close, ESC or click-outside): LOCKED → price + `UNLOCK SLOT`; EMPTY → explanation + `CHOOSE A UNIT` (opens the existing picker); DRILLING → big framed portrait, stats, progress bar with `N S LEFT · DRILLS TAKE 120 S` and a disabled `STILL DRILLING`; READY → `LEVEL UP` via `claim_training()`. Cursor hand states cover slots, popup buttons, picker rows and the store modal.

## 5. Deck screen (v2, PC)

- **Filter chips** (All / Melee / Ranged) with existing icons; pagination 12 cards per page (6 × 2 portrait cards, frames at 320 × 440 ratio), because 16 units cannot fit legibly in the content band.
- **Cards**: rarity frame texture over an empty portrait placeholder, name, type/element, modified Strength, lineup badge `#n` with order arrows when selected. Hover raises the border glow.
- **Sealed units**: unowned units appear darkened with the lock icon and `SEALED — SUMMON TO UNLOCK`; clicking one navigates to the Summon screen. This is the collection hook.
- **Detail panel** (right, 380 px): focused unit (hover or click) with larger frame, base vs modified Strength, passive, equipped artifacts, lineup position, add/remove control.
- **Card info window (pass-11 A, Black Deck `CardInfoPopUp` concept):** clicking any collection or lineup card opens a centered modal window — big framed card with frame light on the left; on the right the name/rarity line, a **skill block** (icon + name + text + passive pips) that opens a **skill info popup** (`SkillInfoPopUp`: icon plate, element chip, wrapped description, innate/level line), an **equipment block of six slot chips** (filled = relic icon + rarity border + `+N` level badge; empty = `+` placeholder) where a filled slot opens a **relic info popup** (`ArtifactInfoPopUp`/`UpgradeWindow`: effect, upgrade level `+0..+3` pips with coin cost and `UPGRADE` button via `upgrade_artifact()`, set pieces worn on this card + `set_ability_label`, equip/unequip toggle), and lineup controls (add/remove/order or `OPEN SUMMON RITE` for sealed cards). ESC, the × button or a click outside closes; the topmost open layer takes all pointer input while the veil is up (`_hovered` restricts hover to that layer).
- Hero banner retained (fixed hero, current modified Strength).

## 6. Summon screen (PC)

- **Backdrop + built-in gateway**: the current four integrated rarity plates are selected by featured rarity, and each plate already contains its own gateway. No separate chamber, circle, or doorway overlay is composited; the transparent aperture shader crops and animates only that plate's source-space opening, then parks under reduced motion.
- **Light shaft** falls on the circle; intensity follows the channel phase.
- **Current portal (2D, integrated plates; provisional visuals)**: a lazy transparent 520 × 520 `SubViewport` uses `summon_aperture.gdshader` to re-sample only the selected plate's built-in gateway. One tier-tinted additive Sprite2D reuses `world/light-glow-alpha.png` for local bloom, with scale clamped to 2.0–2.9 and alpha to 0.06–0.16; it enhances the existing aperture rather than drawing another gate. A low-energy aura, three textured orbit sprites, and a bounded pool of 24 mote sprites remain inside the same viewport; `DeckSummonPortalEffect` provides bounded tier-specific samples, with six motes under reduced motion. The bloom, shader clock, C++ choreography, and motes stay static in reduced motion. No separate chamber/doorway, portal 3D model, camera, mesh, physical light, or HDR glow pass is used. Legacy portal GLBs and the spatial shader remain historical assets only. Post-bloom normal/reduced 1600 × 900 captures pass on SwiftShader; explicit visual sign-off, 1920 × 1080 review, target-renderer appearance, and low-end performance review remain open.
- **Phases**: `idle → channel (0.9 s, circle spins up, shaft brightens) → flash (0.25 s, native impact burst + ring VFX) → reveal (staggered result cards, SKIP always available) → idle`. Reduced motion: channel and flash are skipped; results appear at once with no burst.
- **Rarity vault (idle)**: the pool is arranged per rarity — one section per tier (common → legendary) across the full width. Each section header carries the selected banner's live weight for that tier and the pool size; every visible portrait (frame + art, four per section plus a `+N` chip) carries **that exact card's individual chance** underneath (`weight / pool`, disclosed before pity). `tools/gen_summon_vfx.py` ships the section art inputs; sections are pure draw over live data (`_summon_pool_sections()`), so the numbers can never drift from the roll.
- **Last rites**: a compact single-line ledger under the vault (last three commits: banner, count, new units).
- **Reveal, arranged per rarity**: `_reveal_sequence()` orders the committed receipt common → legendary (stable inside a tier), and `_summon_reveal_rows()` groups it into labelled rarity rows — face-down card backs hold every slot, then cards flip in ladder order so the legend lands last. Each tier has its own reveal theatrics (`_draw_summon_rarity_vfx`): common sparks, uncommon flare, rare light column, epic shockwave ring, and a legendary cinematic (full-room gold veil, towering beam, twin rings, big flare — textures generated procedurally by `tools/gen_summon_vfx.py`, no external engine). Reduced motion skips all of it; skip/reduced still never re-roll (commit-before-reveal untouched).
- **Buttons**: `PULL x1 · N TOK` and `PULL x10 · N TOK`, disabled with a stated reason when funds are short; balance shown next to them.

## 7. VFX and lighting pass

- Reuse the native `DeckImpactEffect` burst at the flash point (presentation-only, bounded, reduced-motion aware) — no new native ABI in this pass.
- New VFX sprites generated procedurally with exact alpha (no keying fringes): expanding `fx-ring`, `fx-spark` star, `light-shaft` wedge.
- Deck cards get a hover shimmer and a lineup-badge pulse; both freeze under reduced motion.
- Buttons draw the existing `primary/secondary` textures (idle + hover) under the current border/label treatment.

## 8. Navigation and routing

- Bottom nav becomes six entries: **World · Campaign · Deck · Summon · Market · Artifacts** (keys 1–6), width recomputed so the row still ends before the motion toggle.
- The World page's `market` marker now routes to the real Market screen; `summon` already routes correctly.
- `_is_interactive`, hover guards and the unavailable-screen fallback all learn the two new destinations.

## 9. Test plan

| Suite | Coverage |
|---|---|
| `summon_transaction_smoke` (new) | validation, exact/insufficient funds, weighted roll seam, guarantee seam, dupe refund, persistence, save-failure rollback, v3 migration |
| `shop_transaction_smoke` (new) | purchase, insufficient, double-buy, starter not sellable, rollback, persistence |
| `desktop_smoke` (extended) | six-item nav, summon/shop routing, deck filters, sealed-unit click → summon, detail panel focus |
| `summon_ui_smoke` (new) | commit-before-reveal ordering, channel→flash→reveal phases, skip, reduced-motion instant reveal, insufficient-funds notice, history append |
| existing seven suites | unchanged expectations; save v4 migration must not break progression/reward/save-integrity |

## 10. Explicit non-goals this pass

- No portraits, no ads, no real-money purchases, no live-ops, no fragment redemption (per plan §9, fragments wait until ownership/recovery are proven).
- No balance claim: costs, weights and strengths are provisional and marked as such in-game and in docs.
- Phone layout untouched, per current instruction.


## 11. Pass-11 C — hub screens (world, town, arena, summon, battle)

Black Deck concepts applied to the remaining navigation surfaces, all on the 1920x1080 page (page-local coordinates, content band x305..1870):

- **World (`MainMenuWindow` button board):** the right panel keeps its explore/objective blocks and gains a **PLACES board** — one hoverable row per destination on the current page (label + `›`), navigating exactly like the map markers. Rows derive from `_world_visible_places()` so the board always matches the EXPLORE segment label; marker and drag behaviour unchanged.
- **Town (`TownHallWindow` SwapStateButton tabs):** the hall is now three tabs — **SERVICES** (four full-width 2x2 service cards with icon, rule and `OPEN ›`), **RECORDS** (centered panel: medallion viewport + stat rows with dividers), **FACTIONS** (2x2 binding cards: element name, level / 10, boost line, a big level anchor on the right, and a `N COINS` cost button — previously a bare number). Tab strip matches the market's rhythm (y296, 170x44, hover feedback).
- **Arena (`ArenaWindow` panel info + bout anatomy):** a **fighter strip** (hero portrait, name, deck ready/not, exhibition rules) sits above the three bout panels; each bout row now shows the **rival's hollow portrait in deck-card language** (art + rare frame) beside name, rival, modifier, purse and flavour; `ENTER BOUT` unchanged. Bout rects shifted to y364/536/708 (156 high).
- **Summon:** banner cards gain hover state (brighter border + glow) and the pointer hand; reveal/pull rects already matched.
- **Battle:** enemy cards wire the orphaned `assets/cards/portraits/hollow.png` through `card["portrait"] == "hollow"` (set by `battle.gd` for every hollow enemy) instead of the blank card face.
- **Inventory overflow fix:** the owned-relic row silently ran off the page past six items — it now paginates **6 per page** with `‹ ›` + `PAGE x / y` (ledger still appears for small collections, unchanged); town `_is_interactive` double-offset and missing faction/tab cases fixed; summon banners added to the pointer-hand set.

## 12. Phase 4 — BDe window chrome & Godot-default removal

- **Godot defaults killed (`project.godot`)**: `config/icon` and `boot_splash` now point at
  generated art — `assets/ui/kit/icon.png` (1024² gilded skull sigil) and
  `assets/ui/kit/splash.png` (1920×1080 framed tarot card on ember field); `bg_color` is
  our navy-black `Color(0.03, 0.04, 0.05, 1)`. The engine logo and robot icon are gone.
  No theme/StyleBox exists anywhere — every in-game surface is custom `_draw`.
- **New kit pieces** (generated + PIL-processed): `window-top-bar.png` (2400×90 gold
  filigree title band), `frame-ornate-9.png` (1024² ornate frame, interior alpha-cleared at
  border 132 / feather 28), `close-button.png` (gold X medallion, circular feather mask).
- **`_draw_window_chrome(box, title, close_rect, ornate)`** (desktop.gd): plate body
  (`_draw_box`) → nine-slice ornate frame → `Window_top` gold title bar (BDe color-coded
  top-bar concept) → dark nameplate chip (title legible on gold) → `CloseButton` texture
  with `TEX_GLOW_GOLD` hover (size <8 px skips the button).
- **Applied to all seven overlays**: card info, skill popup, relic popup, sparring slot,
  battle history, field guide, retreat confirm (`ornate=false`, bar only). Close rects
  redefined inside the bars: `_ci_close` (window end −184), `_ci_pop_close` /
  `_sp_info_close` (end −184), new shared `_hg_close` (1127, 236, 44, 40); every click,
  `_is_interactive`, and `_hovered` path follows the functions.
- **Hover fix**: sparring popup/picker guards added to `_hovered` — buttons inside the
  overlays no longer leak hover through the veil to the page underneath (phase-2 gap).

## 13. Phase 4b — Layout details (summon fit, Scroll_line, tabs, color-coded tops)

- **Summon reveal overflow fixed**: content in `_draw_summon_result` is laid out for a
  168×232 card, but slots shrink to `row_h - 34` when several rarity rows share the
  board — text spilled past the frame. The caller now composes a `fit` scale into the
  fly-in transform and always draws the fixed 168×232 virtual card, so squeezed slots
  scale the whole card (frame, portrait, labels) instead of cropping it.
- **History `Scroll_line`** (BDe scroll concept): slim gold thumb on a dark track at the
  list's right edge whenever the log exceeds 14 entries; position follows
  `history_offset`, height shows the visible fraction.
- **Shared `_draw_tab()`** for town (SERVICES/RECORDS/FACTIONS) and market
  (RELICS/TOKENS) strips: identical plate/border/hover styling plus a BDe `TabsBG`-style
  gold underline seating the active tab on its panel.
- **Color-coded window top**: `_draw_window_chrome` takes `bar_tint`; the retreat/reward
  confirm dialog draws a red `Window_top` (BDe's color-coded title bars) to signal
  danger — all other overlays keep gold.
