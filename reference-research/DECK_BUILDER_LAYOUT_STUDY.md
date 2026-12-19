# Black Deck deck-builder interface study (pass 9)

Evidence tags: `[asset hierarchy]` = names read from an exported GLB's JSON,
`[C# declaration]` = named field/enum in the exported source, `[user directive]` = what
the user asked us to mirror, `[project decision]` = our implementation choice. Reference
revision `16d344fad82b741779e8fe5505907d87e524aaca`. Exported method bodies are stubs —
no pixel positions, no timings and no art were recovered; GLB exports carry no
translations, so exact layout geometry is unknown.

## 1. The deck panel: hero + exactly eight cards

`models/DeckPanel.glb` `[asset hierarchy]` (2,950 nodes):

```
DeckPanel
├── NormalState
│   ├── HeroCardRoot ── HeroCard          ← ONE hero card, its own root
│   └── CardsRoot ── Card × 8             ← EXACTLY eight unit cards
├── GodsState ── CardsRoot ── GodCard × 6 ← alternate six-slot mode
└── CheatCopyPasteDeckPanel (Copy/Paste)  ← cheat tools, not UI to mirror
```

Readings:

- The reference deck is **one hero card + eight unit cards** — the eight matches our
  `game.selected` lineup exactly (`deck_ready()` = eight units).
- The hero is structurally separated (`HeroCardRoot`), not one of the eight: it gets its
  own treatment — the natural place for the user's requested **big hero portrait**.
- Each card subtree carries `ButtonTransform` (cards are buttons) and per-card
  `Icon + LevelText` rows (level badges on cards).
- The GLB has no node translations, so whether the eight cards sit 4×2 or 8×1 cannot be
  read from the export; the **4×2 grid is the user's directive** `[user directive]`
  ("4*2 (ligne*row) cards for unit"), which we follow.

`models/DeckBuilderWindow.glb` `[asset hierarchy]` (4,168 nodes):

```
DeckBuilderWindow ── Main
├── DefaultBackground ── Image + Vignette
├── SafeArea ── FixedContent + ActionBlock
└── Shadow
```

A standard windowed shell: background image with vignette, fixed content area, action
block (confirm/cancel strip).

## 2. The window's C# structure

`DeckBuilderWindow.cs` `[C# declaration]` (serialized fields):

| Field | Meaning |
|---|---|
| `ScrollRect scrollRect` | The collection scrolls (long lists, not fixed pages). |
| `TopPanel topPanel` + `TMP_Text titleText` | Window chrome and title. |
| `DecksPanel decksPanel` + `LayoutElement` + `decksBlockRect` | Multiple saved decks with a collapsible block. |
| `CardCollectionPanel cardCollectionPanel` | The browsable collection (separate from the deck panel). |
| `CanvasGroup buttonsBarCanvasGroup` | Bottom action bar that can fade out. |

`DeckBuilderWindowData.cs` `[C# declaration]`: `DeckId`, `DeckType`, `IsDefenceDeck`,
`SelectedDeck`, `IsSelectMode`, `AvailableTags` — decks are identified documents with
tags; selection mode exists.

## 3. Filters: card type AND attack type — the user's "hero and units" filter

`CardFilter.cs` `[C# declaration]`:

```
CardTypes CardType   = Unit;   // None/Unit/Hero/Boss/DungeonBoss/GuildBoss/God/Altar
FilterAttackType AttackType = All;  // All/Melee/Ranged
FractionType Fraction; int Rank; int TribeId;
bool IsMatch(IDeckCard / IConfigCard); IEnumerable Apply(cards);
```

`ConfigEnums.CardTypes` `[C# declaration]`: `None = -1, Unit = 0, Hero = 1, Boss = 2,
DungeonBoss = 3, GuildBoss = 4, God = 5, Altar = 6`.

`FilterCardPopUp.FilterAttackType` `[C# declaration]`: `All = 0, Melee = 1, Ranged = 2`.

`CardCollectionPanel.cs` `[C# declaration]` — capacity readouts per type:

```
TMP_Text capacityUnitsText;  TMP_Text capacityHeroesText;
GameObject unitsCapacityState;  heroesCapacityState;  capacityState;
CardsDynamicGrid cardsDynamicGrid;   // the grid re-flows (dynamic layout)
CardCollectionTitlePanel cardCollectionTitlePanel;
```

Readings:

- The collection **separates hero capacity from unit capacity** (two states, two text
  counters) — this is the "filters for hero and units" the user wants `[user directive]`,
  and it lines up with `CardFilter.CardType`.
- Attack filtering (All/Melee/Ranged) exists exactly as our current deck chips do.
- `CardsDynamicGrid` = cards re-flow dynamically when filtering (not fixed slots) — our
  paged strip with fixed slots is a legitimate simplification.
- `DeckDynamicGrid`, `DeckDynamicController`, `DeckCardSorter`, `DeckCardColor`
  `[C# declaration]` names confirm the deck itself is a dynamic grid with sorting and
  per-card colour coding.

## 4. What pass 9 builds `[project decision]`

Layout (page coordinates, content column x305–1870; screen x = page x − 130):

| Zone | Rect (approx) | Content |
|---|---|---|
| Big hero panel | `305, 344, 430, 500` | Generated hero portrait (`assets/production/deck/hero-portrait.png`) in an ornate frame, name/type/strength/ability, one slow sheen sweep (the single ambient of this screen). |
| Deck grid 4×2 | `757, 344` → 4 cols × 156×200, gap 16/14 | The eight lineup cards in battle order: `#n` badges, ‹ › reorder arrows, empty slots drawn dashed when the lineup is short. |
| Filter row (under grid) | `757, 770, 676, 38` | Segmented slab **ALL / HEROES / UNITS** (the `CardType` dimension, one moving slab per oil-ui) + attack chips **ALL / MELEE / RANGED** (`FilterAttackType`, keeps `deck_filter`). |
| Collection strip | `757, 848` → 6 compact cards 106×136 | Filtered pool (hero included when ALL/HEROES), click to focus/toggle, sealed cards open the Summon rite; ‹ › pagination + `LINEUP n/8 · SEALED n` capacity line (the reference's dual capacity texts). |
| Detail panel | `1490, 258, 380, 592` | **Unchanged** (reorder/remove/summon buttons keep their exact rects — tests stay green). |

Behaviour decisions:

- Default filter `deck_kind = "all"` shows **hero card first, then units** (hero slot is
  `__hero__`); `units` hides the hero card; `hero` shows only the hero card. The big
  portrait always shows the hero — the grid filter only changes the strip.
- The hero card in the strip is never removable (the hero always leads); focusing it
  shows hero details in the detail panel.
- Deck-grid cards are the deck's eight slots; clicking one focuses it (detail panel
  drives reorder/removal exactly as before, arrows also work directly on the card).
- Collection strip cards keep the current toggle-on-click behaviour; sealed cards keep
  the Summon hook.
- Entrance: hero panel first, deck cards staggered 60 ms apart (oil-ui first-entry
  rule), played once per arrival on the screen, frozen under reduced motion.

## 5. Explicit non-conclusions

- No reference positions, sizes, colours, fonts or art were recovered; our navy+gold
  layout is original.
- Whether the reference's eight cards are 4×2 cannot be proven from the export — we
  follow the user's directive.
- `DecksPanel` (multiple saved decks) is **not** implemented in Deck of Doom; we keep a
  single editable lineup like our current rules.
- Cheat copy/paste panel ignored.
