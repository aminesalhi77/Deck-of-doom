# Pass 10 — reference study: summon pity, offers, equipment sets, sparring, battle layout

Scope: the pass-10 work items (A–J in `PASS10_PLAN.md`) read against the pinned
`game-ref` revision `16d344f` (Black Deck) as reported in `reference-research/`.
The reference is **read-only design vocabulary**, never shipped data, code or art
(GAME_RULES §25, pass-6 provenance rule). Where the reference only declares a
shape without verified behaviour, the section says so and the implementation
follows our own rules documents instead.

## 1. Summon banners and pity — `SUMMON_EXECUTION_AND_DECK_OF_DOOM_PLAN.md`

- The reference gacha declares banner/currency/pool/pity *interfaces*; exported
  logic is stubbed, so exact pity curves are not recoverable. The plan's
  recommendation: a per-banner counter that guarantees the featured tier at a
  published threshold, with the counter resetting on any featured-or-better hit.
- Our locked interpretation (user, Q4 + banner note): **four banners**
  (verdant/azure/violet/rainbow), each with its own featured tier, its own
  counter, its own guarantee and its own token price; pools always contain
  **every** tier; an early epic on a rare-banner resets the counter to 0.
- Implementation: `game_state.SUMMON_BANNERS` + `BANNER_RATES`,
  `summon_on_banner()`, `_roll_banner_batch()` (per-pull pity), receipts carry
  `banner` + `pity`. UI: four sigil cards with a live `n / cap` pity bar on the
  summon screen; pulls pay in **tokens**, not coins.
- Native helper: `deck::OfferRng::weighted_pick` (boundary-tested in
  `native/effects/test_deck_math.cpp`) documents the shared weighted-roll
  contract; GDScript keeps its seeded `rng` for save-compatible rolls.

## 2. Shop vs Market — two screens (locked Q4)

- The reference economy separates a **shop** (time-gated offers, supplies) from
  a **market** (currency exchange, equipment). No cards are sold in either
  (explicit user rule: "in the shop we cant buy cards").
- Implementation:
  - **THE MARKET** (nav `shop` id + world circle): token crates
    (`TOKEN_PACKS`) and equipment grouped under rarity headers
    (`rarity` field on `ARTIFACTS`), plus the 3D relic showcases.
  - **THE SHOP** (linked from the market): rotating **daily offer**
    (free bundle whose variant rotates by calendar day via the native
    `DeckOfferRng.day_variant`), a **weekly bundle** (tokens + one unreached
    relic, once per ISO week) and repeatable **supplies** crates.
- Daily/weekly keys are plain local date strings — deterministic per client,
  no server, matching the project's offline-save model.

## 3. Equipment: rarity stars, abilities, sets — `CARD_PROGRESSION_EQUIPMENT_DEEP_DIVE.md`, `EQUIPMENT_EXECUTION_AND_DECK_OF_DOOM_PLAN.md`

- The reference equipment model declares rarity tiers (Common→Legendary),
  flat/percent/faction stat categories and **set definitions with a
  count-to-bonus**. Numeric values are not recoverable from stubs.
- GAME_RULES §15 requires set bonuses to be per-card loadouts; the user locked
  thresholds **2 / 3 / 4 pieces → +5% / +10% / +15% Strength** on that card.
- Implementation: `SET_NAMES`, `SET_BONUS_BY_PIECES`, counting inside
  `modified_card()`; `set_progress()` feeds the inventory tracker. Stars are
  `rarity_stars()` (★ filled by rarity rank); each piece carries a named
  `ability` shown next to its stat line. Two sets exist: **STANDARD ISSUE**
  (starter trio + one crate piece) and **ASHEN CIRCLE** (the three sale relics).

## 4. Sparring Pit — timed training, manual level-up (locked Q3)

- The reference declares level/XP/upgrade request *shapes* only. Our design:
  six slots, one open at the start, escalating unlock prices, a 120-second
  drill clock, and a **manual** `LEVEL UP` claim that grants +2 Strength
  permanently (`unit_levels`, surfaced through `unit_by_id`).
- The world-map **Summon circle became the Sparring Pit circle**; summoning
  itself stays in the bottom nav (locked Q3). The pit screen is its own
  layout: slot grid, unit picker overlay, progress bars.

## 5. Town Hall faction percentages (locked G)

- GAME_RULES §4: factions do not grant stats by themselves — but the user
  locked a Town Hall **% Strength boost per faction**. We bind factions to the
  four elements (every unit now has an element; starter melee joined fire /
  lightning / frost so melee bursts show their element on the enemy card, as
  the battle directive requires).
- Each binding level = +2% Strength for that element (cap 10 = +20%),
  cost 250 × (level + 1), applied in `modified_card()` so battles, previews and
  the deck screen all see it. Town Hall shows a four-panel binding strip.

## 6. Card skills — Black Deck ability model (locked H, read-only)

- `ABILITIES_EQUIPMENT_AND_VFX_DEEP_DIVE.md` + `rules/CARD_ABILITIES_AND_EFFECTS.md`:
  a card declares attack, two passives and a leader ability; triggers include
  before/after attack, kill, shield break, parry; lightning *suppresses*
  passives; a card is immune to its own element.
- Our battle script already resolves the element loop (`_apply_element`,
  `_apply_passive`, DOT ticks, freeze, silence, same-element immunity).
  Pass-10 surfaces it as **skills**: `ELEMENT_SKILLS` (SCORCH / DEEP CHILL /
  VENOM / SURGE) plus explicit passives (REGENERATE), and rarity opens
  **passive slots** (1/1/2/2/3) shown as pips in the deck detail panel.
- No new battle mechanics were invented; every skill text documents a rule the
  engine already executes.

## 7. Battle board layout — `BATTLE_MECHANICS_AND_DECK_OF_DOOM_PLAN.md`, `DECK_BUILDER_LAYOUT_STUDY.md` §4, `OIL_UI_DESIGN_STUDY.md`

- Six field slots + three reserves per side; our side is **always left**;
  zero action buttons — press own card, press enemy card; melee trades pre-hit
  HP both ways, ranged never self-damages, only a frozen card cannot counter.
- Coordinates were validated against the `PAGE_CENTER_OFFSET (−130, 0)` rule:
  page space for drawing, window space for clicks; slot columns player
  `[170, 430, 690]` / enemy `[1250, 1510, 1770]`, rows `[175, 545]`,
  240×330 cards; centre column holds VS/prompt/ready/result, with GUIDE and
  HISTORY at y 700 (the result plate runs *before* them in the click handler).
- Oil-UI motion numbers (snap 350–400 ms, echo +40–80 ms, ambient one per
  screen) still govern the rite and reveal; card hover is **scale-only**
  (user override of the reference's ±3.5° tilt).

## 8. Native cores and vendored libraries (locked I)

| Piece | Where | Test |
|---|---|---|
| `FrameBeam` rarity beams (tiered speed/brightness, dual legendary heads, reduced-motion park) | `native/effects/frame_beam.{hpp,cpp}` → `DeckFrameBeam` | doctest + `test_motion_cores.cpp` |
| `OfferRng` day rotation + boundary-safe weighted pick | `native/effects/offer_rng.{hpp,cpp}` → `DeckOfferRng` | `native/effects/test_deck_math.cpp` |
| **doctest 2.5.0** (MIT) vendored | `thirdparty/doctest/doctest.h` | `test_deck_math.cpp` — 4 cases, 278 assertions |
| godot-cpp submodule | `thirdparty/godot-cpp` @ `7d69bf2` | extension builds (debug + release) |

Note for future passes: **headless runs load `template_debug`**, the editor
loads the debug lib and release exports the release lib — rebuild **both**
targets after touching native sources, or classes silently vanish behind
`ClassDB.class_exists` guards.

## 9. What the reference did NOT give us (honest gaps)

- No verified per-card ability list, no exact pity curve, no offer price table,
  no set-bonus numbers — every figure above is our own (locked by the user or
  chosen under "careful pricing").
- `game-ref` stayed un-cloned this pass; the 27 study files covered every
  pass-10 question. Re-init only if a future item needs a source file the
  studies never quoted.
