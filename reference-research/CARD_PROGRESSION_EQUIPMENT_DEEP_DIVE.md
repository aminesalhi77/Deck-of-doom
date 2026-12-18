# Card progression and equipment — cross-layer deep dive

## Scope and method

Pinned reference commit `16d344fad82b741779e8fe5505907d87e524aaca`. Cross-checked current-snapshot first-party C# enum declarations, card/config/equipment interfaces, selected model/feature/request-handler signatures and sampled low-level method blocks. Also read the current project's `scripts/game_state.gd`. No source or assets were executed, no actual card/config table was recovered and the game was not run. The C# decompiler produces default-return bodies; ISIL may omit instructions or calls. Names are evidence of structure, not complete behavior.

Project-facing modules:

- `../rules/CARDS_RARITY_AND_PROGRESSION.md`
- `../rules/CARD_ABILITIES_AND_EFFECTS.md`
- `../rules/EQUIPMENT_AND_SETS.md`

## 1. Evidence chain and conclusions

### Card identity and state

1. `unity-scripts/BlackDeck/BlackDeck/IConfigCard.cs` describes a shared definition (rarity, types, Strength-related stats, attack pattern and several ability lists).
2. `IDataModelCard.cs` describes a stored card instance with independent `Id`, `ConfigId`, rank, level, XP, ascension, ability-level list, equipment list and foil level.
3. `unity-scripts/BlackDeck.Data/BlackDeck/Data/DataModelCard.cs` declares corresponding fields/properties; `DeckCard.cs` exposes combined config, instance and many derived stat categories. Its `UpdateStats` C# body is a stub and its ISIL block has 162 unsupported-instruction markers. Therefore no exact stacking/rounding formula is established.
4. `unity-scripts/BlackDeck/BlackDeck/IDeckCard.cs` exposes `GetAbilitiesBySlot`, `GetAbilityLevelBySlot` and separate base/artifact/skills/trait/skin/Town Hall/arena-related properties. These are declared components, not evidence they all stack, apply simultaneously, or calculate in property order.

### Rarity versus rank

- In this snapshot `ConfigEnums.RarityType`: None, Common, Uncommon, Rare, Epic, Legendary. `RankType`: None, Rank1–Rank6. These are distinct enum types and the card instance has its own rank. Enum names do not establish which rarity starts with which rank, whether rarity upgrades or what stars represent visually.
- `IConfigCardUpgrade.GetCardMaxLevel(int rank, RarityType rarityType, IConfigTownHallCardLevelsCap capConfig)` accepts rank, rarity and a cap config. Its ISIL sample has 26 unsupported markers; no exact cap formula follows.
- `CardUpgradeConfig.GetCardLevelExp(level, rank)` sample contains `Math.Min`/`Math.Max` and two nested list lookups with no explicit `NotImplemented` marker. This is evidence consistent with a bounded table lookup, not a recovered XP table. Memory offsets, helper calls, initial indexes and actual values still need validation; zero markers alone does not prove an export correct or complete.
- `GetCardLevelByExp` names `level` and `excessExp` outputs. This shows an API can return an excess value, but not whether excess is retained, discarded, refunded or consumed by any caller.

### Abilities and evolution

- `IAbilitiesObjects` includes `Level`, `Ascension`, `Abilities`, and `ID`; `IConfigCard` has attack, passive 1, passive 2 and leader lists; `ConfigEnums.AbilitySlot` also names Hero, Foil and Trait. Names and containers alone do not establish unlock rules.
- The selected `DeckCard.GetAbilitiesBySlot` ISIL consists of a dictionary access after loading a member, with no unsupported marker. That establishes an apparent lookup in this lifted version, not missing-key policy, how the dictionary is populated or any level calculation.
- `IConfigAbilityBase` declares triggers, targets, priorities, tags, limits, chance, accuracy, value, duration, death-removal and suppression-related data. Ordering, formulas, defaults and runtime effect semantics are unresolved.
- Card-level, evolve, ascension and ability-upgrade request and feature interfaces expose preview/cost/eligibility operations. `CardEvolveRequest` supplies card IDs and resource/rarity/amount tuples. This is not proof that a specific material is accepted or that evolution resets level.
- Selected ISIL: `DataFeatureCardEvolve` readiness/sacrifice-count samples contain 8 and 3 unsupported markers. `CardEvolveRequestHandler.HandleRequest` spans roughly 2,600 lifted instructions and has 208 unsupported markers; ascension's handler has 209. Neither supports a reliable reconstruction of validation, price or transaction order.

### Equipment

- Use `unity-scripts/BlackDeck/BlackDeck/EquipmentSlot.cs`, not just the similarly named `BlackDeck.Data.Legacy/BlackDeck/Data/V1192/EquipmentSlot.cs`: both contain names Sword, Helmet, Shield, Gloves, Chest, Foot, Ring, Necklace, Banner, Foil with None/Count. Even current enum membership does not show actual equipped slots or unlock rules.
- Current `EquipmentRarity.cs` lists None/Common/Uncommon/Rare/Epic/Legendary, no Mythical. A previous project note mentioned Mythical in recent updates; this specific pinned snapshot does not substantiate it and cannot answer later-version claims.
- `EquipmentAttributeType.cs` lists flat/percent Strength, conditionally named attack/card/faction percent Strength and critical chance/damage categories. These are not numerical formulas. `IDataModelEquipment` has ID, slot, rarity, rank, level, attributes and set; `IDataModelEquipmentAttribute` declares type, level, value and percent-display flag.
- `IConfigEquipment` has configurable max slots, slot lock queries, set and generation references and rank-related upgrade options. `IConfigEquipmentLockSlot` names slot, lock type and value. This does not prove a specific star threshold or that each enum member is an equippable slot.
- `IConfigSetEquipment` declares set ID, faction, `CountToBonus`, effects and abilities. Actual thresholds, faction restrictions, set coexistence and stacking remain unverified.
- `EquipmentPrimaryStatGenerationConfig` declares rank/level/slot/attribute lookup. Secondary generation declares a rarity/level/attribute-index/slot lookup and an RNG-accepting value query. The short ISIL `GetLevel` sample calls another config lookup and loads a field; it cannot establish how that referenced config was chosen or any unlock interval. The main random-value sample contains unsupported instructions.
- `FeatureLevelUpEquipment` declares upgrade option, cost, max-level, chance key, attribute-level unlock and preview operations. Its relevant ISIL samples have unsupported markers. An exposed chance-key API is not proof of randomized upgrades.

### Foil and data provenance

`IConfigFoil` and `IConfigFoilLevel` declare foil levels, rarity-dependent price, power, crit chance/damage, max-level and essence-return queries. Their existence does not show actual values, eligibility, the meaning of `Power`, or a definitive visual treatment. Some stat-related skin/trait interfaces also exist but their player-facing/economic semantics remain open.

A targeted search of `data/` filenames for card-upgrade/equipment/ascension/config names found matching icon-like JSON names, not a clearly identified live upgrade table. Selected `.bytes` headers indicate heterogeneous formats; this limited filename/header sample is **not an exhaustive content audit**, so missing values must not be claimed absent. Do not connect to endpoints or execute downloaded content.

## 2. Current project audit

`scripts/game_state.gd` defines ten fixed unit dictionaries, one fixed hero, three fixed artifact dictionaries and one selection array of definition IDs. Equipment maps artifact ID to card ID; its stat function adds flat bonuses and a percentage of base Strength with flooring. Artifact upgrade cap is 3 and costs are `25 × (level + 1)`; these are local project numbers. The save routine writes JSON directly after in-memory state mutation, and reports `last_save_ok`; this inspection does not establish atomic writes or rollback. Card-instance duplication, level/XP, evolution, ascension, per-slot skills, set bonuses, typed equipment slots and accessory restrictions are not implemented there.

## 3. Critical decision and test questions

1. Rarity and rank mapping: decide whether rarity is immutable, rank changes through evolution and the displayed star labels; test combinations without assuming reference behavior.
2. XP cap and excess: decide whether overflow is retained, refunded, discarded or convertible; preview must match commit at every boundary.
3. Sacrifice protection: define treatment of target card, duplicate selection, favorite/locked cards, equipment, deck membership and last owned copy; confirm destructive actions.
4. Derived stat order: define buckets, conditional applicability, caps and rounding before balance work. Example: adding 10 flat then 10% can differ from applying 10% to base then adding 10; do not silently mix preview and combat formulas.
5. Sets and slot locks: choose eligible slot types and thresholds, define migration when a card loses eligibility, and never infer 6+3 behavior only from enum labels.
6. Transaction durability: one idempotent commit for costs and state; plan recovery from interrupted save, duplicate input, stale preview and unknown schema.
7. Ability state: separate definition, owned skill level, per-battle counters and temporary effects. Define tick/trigger ordering and protect against infinite chains.
8. Presentation: show clear card/gear stats, progression and source breakdown, but keep hero/unit portrait placeholders empty under the user's current instruction. PC first; Godot 4.7 validation remains outstanding.

## 4. Next evidence

Trace actual serialized config provenance and data loaders, level/ascension/evolution request-handler paths, item generation and reward-grant transactions. Investigate actual tables only after verifying that a file is gameplay configuration rather than sprite metadata or advertising data. Source revision, potentially remote values, licenses and unsupported instructions remain explicit limitations.
