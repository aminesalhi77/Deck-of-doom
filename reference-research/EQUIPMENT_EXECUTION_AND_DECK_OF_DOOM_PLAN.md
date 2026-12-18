# Part 3: equipment configuration, transactions and Deck of Doom

Reference revision `16d344fad82b741779e8fe5505907d87e524aaca`. This pass follows equipment data, generation, upgrade/transfer APIs, UI declarations and selected native/ISIL method sections. Reference `.cs` bodies are often empty/default-return decompiler stubs; method names are not proof of implementation. `[Declaration]` denotes the exported API/data structure, `[ISIL observation]` a narrow instruction-level result, `[Search]` an explicitly bounded data search and `[Project]` our own proposed mechanics. The report does not establish reference equipment values, probabilities, slot unlock rules, set thresholds or atomicity.

## 1. Equipment instance and ownership

- `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IDataModelEquipment.cs` exposes item `Id`, `EquipmentSlot`, `Rarity`, `Rank`, `Level`, attributes, `SetId`, faction and config references. It has `GetScore(card)`, `IsAttackTypes` and `IsFractionType` queries; signatures alone do not prove how scoring or eligibility works.
- `[Declaration]` `unity-scripts/BlackDeck.Data/BlackDeck/Data/DataModelEquipment.cs` has serialized fields for set, slot, rarity, rank, level, attribute types and config ID and several constructors. It also caches attributes and config references. Its methods are stubs in this export; no conclusion that generated attributes are always stored or always recalculated is supported.
- `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IDataModelCard.cs` exposes an equipment list. `IDataModelEquipmentAttribute.cs` exposes attribute type, value, level and percentage flag. This suggests equipment and attributes are independently modeled from the character, but exact ownership, persistence and transfer guarantees require handler investigation.
- `[Declaration]` The current `EquipmentSlot.cs` enum names Sword, Helmet, Shield, Gloves, Chest, Foot, Ring, Necklace, Banner and Foil, plus `None`/`Count`. `IConfigEquipmentLockSlot.cs` exposes slot, lock type and value. Enum membership does not prove that every named item is an active equip slot or when it unlocks.
- `[Declaration]` Equipment rarity has Common, Uncommon, Rare, Epic and Legendary; rank and level are separate fields. No reference upgrade cap or rarity-to-rank mapping was established.

Artwork depicting armor or weapons is not evidence of owned gear; nonhuman character art does not prove it is unable to equip an item. Our own compatibility rules should use data, not body shape.

## 2. Attribute types and generation

`unity-scripts/BlackDeck/BlackDeck/EquipmentAttributeType.cs` enumerates flat Strength, general Strength percentage, Melee/Ranged/Hero and ten faction-named Strength percentage categories, plus critical chance and critical damage. Labels do not establish condition ordering, percentages, actual item rolls or whether every category is active.

`IConfigEquipmentPrimaryStatGeneration.cs` declares `GetValue(rank, level, slot, attributeType)`. `IConfigEquipmentSecondaryStatGeneration.cs` declares `GetValue(rank, slot, attributeType, attributeLevel, random)` and `GetLevel(rarity, level, index, slot)`. `IConfigItemGenerationDefinition.cs` exposes keys for slot/set/rarity/rank/primary and a stat list; `IConfigItemGenerationWeight.cs` exposes a weighted random-value query with filter/ignore values. Config types point to table-driven and RNG-related interfaces; they do not give the real tables or a complete generation pipeline.

### Narrow ISIL observations

Sources below are under `source-code/cpp2il_isil/IsilDump/BlackDeck.Config/BlackDeck/Config/`. They are native/ISIL exports and should be cross-validated before asserting behavior; field offsets or calls are not complete rules:

- `[ISIL observation]` In `EquipmentPrimaryStatGenerationConfig.txt`, `GetValue(rank, level, slot, attributeType)` calls `GetEquipmentPrimaryStatConfig` with those arguments; on the non-null path it reads a float at offset +32 and returns it. A null path calls an unresolved address. This supports a lookup-shaped operation, **not** the table contents, duplicate match policy or failure behavior.
- `[ISIL observation]` `EquipmentSecondaryStatGenerationConfig.txt`'s `GetLevel(rarity, level, index, slot)` calls `GetEquipmentSecondaryStatLevelConfig`; the non-null path reads an integer at +36 and returns it. The config class declares `attributeLevel`, but we have not independently proven its runtime field offset; do not label the loaded integer as a known numerical unlock value.
- `[ISIL limitation]` Secondary `GetValue` overloads include `NotImplemented` instructions, rounding calls and indirect calls; the available excerpt is insufficient to reconstruct distribution or rounding rules.
- `[ISIL limitation]` `BlackDeck.Data/BlackDeck/Data/LevelUpEquipmentRequestHandler.txt`'s `HandleRequest` section contains many unsupported instructions (128 in this dump); the equip handler section contains 89. Some call names are recognizable, but the complete control flow, order, error handling and transaction semantics cannot be safely inferred from them.

## 3. Upgrade, sets and UI

- `[Declaration]` `IConfigEquipmentTable.cs` provides buy/sell/upgrade-price and random-weight queries. `EquipmentTableConfig.cs` declares tables named upgrade-by-rank/level, rarity/set/rank/slot multipliers and extra sell price. These names do not establish the exact price formula or cost on failure.
- `[Declaration]` `IFeatureLevelUpEquipment.cs` exposes upgrade, cost, max-level, attribute unlock and chance-key queries. `IDataLevelUpEquipmentChanged.cs` includes `IsSuccess`, `Price` and `StartLevel`. `ArtifactUpgradeWindow.cs` declares chance, success/failure states, an auto-upgrade control and effects. Together they show a success/failure-related presentation and event model; they do **not** prove every upgrade is probabilistic, the odds, whether a failure consumes currency or whether equipment can be destroyed.
- `[Declaration]` `EUpgradeOption.cs` names `manual`, `level`, `toLevel4`, `toLevel8`, `toLevel12`, `toLevel16`. These option labels are not proof that all items cap at 16, that upgrades are guaranteed, or of actual milestones/unlocks.
- `[Declaration]` `IConfigSetEquipment.cs` exposes ID, `CountToBonus`, effects, abilities, faction, pieces and auto-equip weight/tags. `IFeatureEquipmentCollection.cs` provides set queries and methods for auto-equip and undo. Actual set names, thresholds, repeated set stacking and scoring have not been recovered.
- `[Declaration]` `EquipOrUnEquipEquipmentRequest.cs` holds equip/unequip ID lists, card ID, `IsDestroy`, `IsAll` and an event source. `LevelUpEquipmentRequest.cs` contains equipment ID and an optional card ID. A request payload is not a verified transaction sequence, ownership rule or proof of server authority.
- `[Declaration]` `ArtifactsWindow.cs` declares set/accessory tabs, compare panes, filters, sell and count controls. The C# layout and handler bodies do not prove runtime appearance or exactly how equipment is compared.

All paths above without directories refer to the corresponding `unity-scripts/BlackDeck/BlackDeck/` interface/request; `ArtifactUpgradeWindow.cs` and `ArtifactsWindow.cs` are in `unity-scripts/BlackDeck.UI/BlackDeck/UI/`, and `EquipmentTableConfig.cs` is in `unity-scripts/BlackDeck.Config/BlackDeck/Config/`.

## 4. Where are real tables?

`[Search]` Recursively parsed **2,758 / 2,758** extracted `data/*.json` files and checked exact case-sensitive keys `upgradePriceByRankAndLevels`, `rarityMultipliers`, `configEquipment`, `attributeLevel`, `countToBonus`, `primaryStatKey`, `secondaryStatConfigs` and `equipmentSlotConfigs`. No matching keys were found. This excludes alternate casing/names, binary entities, bundles and remote sources; it is not proof the real data does not exist.

Continue Part 1's `EntitySerializer`/`GlobalConfig` provenance investigation and locate actual set/stat records before attributing numbers or named bonuses to Black Deck.

## 5. What Deck of Doom currently implements

`scripts/game_state.gd` defines three original fixed artifacts, each with a string ID and flat or percentage Strength bonus. `equipment` maps those artifact definition IDs to a character **definition** ID; `upgrades` tracks a level from 0 to 3. `toggle_artifact` moves a single artifact owner or unequips it, subject to a six-items-per-card limit; it does **not** validate an equipment slot or set. `upgrade_cost` is 25 times the next level, and success is deterministic if affordable. These are project rules, not verified reference rules.

`modified_card` copies the dictionary and computes `base + flat + floor(base × percent / 100)`, with its own upgrade increments. `tests/progression_smoke.gd` asserts this behavior. The save is direct JSON version 3; callers mutate state and then call `save()` without rollback on save failure. This is not an atomic or crash-safe transaction. There are no independent duplicate item/card instances, generated loot stats, set thresholds, auto-equip or chance-based upgrades yet.

## 6. Proposed original GDScript design

### Model

- `EquipmentDefinition`: original ID, localization keys, visual placeholder/icon, slot, set ID, compatibility predicate, stat schema and upgrade rules. Definitions are immutable data.
- `EquipmentInstance`: unique persistent ID, definition ID, rank/rarity if supported by our design, level and generated/rolled attributes, with generation version. Two copies can share a definition but never an instance ID.
- `OwnedCard`: references instance IDs by slot; validate one item per slot, item ownership and compatible/unlocked slot according to our own chosen rules. Item assignments have one authoritative representation; any reverse lookup is a derived index, checked for consistency.
- `SetDefinition`: thresholds, stat/ability effects, eligible items and explicit stacking policy. Do not assume that a set grants two copies of a bonus at twice its threshold unless our definition explicitly says so.
- `StatBreakdown`: base, progression, flat item, percent item and active set contributions, with exact operation order, rounding, caps and non-finite/overflow handling. Both collection preview and battle setup call the **same** pure calculator.

The exact slots, unlocks and values will be project decisions. Keep original art and names; use empty character frames and no hero/unit portraits during the current pass.

### Transaction proposal for equip, move and sell

1. Capture inventory revision and validate card instance, item instance, slot, locks, compatibility, current owner and any required cost/capacity. A stale preview is rejected and refreshed.
2. Build a prospective state: remove the item from its previous location, resolve the existing destination item according to explicit inventory-capacity policy, equip the new item and recompute set/stat previews. An item cannot be owned by two cards or occupy two slots.
3. Persist a complete new save with a tested temporary-file/backup/recovery protocol **before** reporting success; if persistence fails, restore or retain prior state. A rollback strategy and crash recovery must be implemented and tested—an intention to write a temp file does not prove durability or atomicity on every filesystem.
4. Emit one committed change event for the UI; animation completion must not perform another move. Selling validates selection, protects equipped/favorited items according to our chosen policy, removes each eligible instance once and grants currency once. Use durable operation IDs/receipts if supporting retried requests; don't invent server authority.

### Upgrade proposal

Initial project upgrade behavior may remain deterministic for compatibility, or we can design explicitly disclosed chance/failure rules later. Before adding failure, define cost on failure, level retention, maximum level, random seed source, outcomes, auto-upgrade stop criteria and save/retry behavior. Never present Black Deck option names or arbitrary percentages as proven rates. Results and costs must be committed exactly once, then illustrated with original success/failure VFX. Reduced motion must not affect outcome.

### Auto-equip proposal

Start with a deterministic, explainable scoring policy (documented weights, tie-breaking, set tradeoffs and compatibility) and show changes before confirmation. A greedy selection is not guaranteed globally optimal; don't label it “best” without proving the optimization objective and algorithm. Undo is a new validated transaction against current revision, not an unconditional promise if equipment or currency changed in the meantime.

## 7. Safe migration from current save v3

Coordinate with the character-instance migration in `CHARACTER_CONFIGURATION_AND_DECK_OF_DOOM_PLAN.md`:

1. Assign stable collision-safe instance IDs to the existing three starter items and one owned instance per starter character; preserve original IDs as definition IDs.
2. Map each v3 `equipment[artifact_id]` owner through the old-character-ID → new-owned-instance-ID map, and preserve each `upgrades[artifact_id]` value. Existing v3 has no slot concept, and may assign multiple artifacts to one card. Do **not** discard or silently collapse them when adopting one-item-per-slot: first define a compatibility slot mapping or keep legacy assignments as a clearly supported transitional ruleset; if impossible, preserve the items in inventory and report the change.
3. Carry selected deck, hero, coins, campaign progress and reduced-motion preference; keep unknown/unmappable fields in a recoverable backup, report the issue and make migration idempotent. Verify by round-trip and retry tests before replacing the old save.
4. Keep existing `modified_card` output and smoke tests under a compatibility policy until the new calculator and UI migration are ready together. Project-specific values are not Black Deck facts.

## 8. Acceptance tests

- Catalog rejects duplicate/missing IDs, invalid slots, unsupported attributes, invalid rarity/rank/level, out-of-range/nonfinite values and broken set references without altering inventory.
- Duplicate items and cards remain distinct; move/equip/unequip cannot duplicate items, violate locks or lose a displaced item; interrupted and stale transactions leave a recoverable state.
- Correct set activation, multiple threshold behavior, conditional stat applicability, rounding/caps and equipment upgrades follow *our documented definitions*. Preview and battle snapshot agree for the same mode.
- Deterministic RNG tests for any generated item or probabilistic upgrade; disabled/invalid all-zero weights rejected. Report actual effective probabilities if displaying them.
- Upgrade failure, repeated input, full inventory, sell protection, save write/rename failures and restart/retry do not duplicate currency or destroy data. Auto-equip respects constraints and its undo checks current state.
- Test v3 migration for three starter items, upgraded and moved gear, eight selected units, hero, currency and settings. Add coverage for collisions, malformed legacy data and repeated migration.
- Validate on Godot 4.7 and separately in a graphical desktop run; no gameplay code or Godot tests were run during this research pass.

## 9. Next inspection

Trace card/gear serialized entity provenance and table loading; reconstruct item-generation lookup and upgrade handler control flow only where supported; verify UI and sound timing in context; find real examples tying a character, item, set and final stat together. In parallel build and test the original GDScript catalog/instance/transaction layers, with provisional project numbers labeled as ours.
