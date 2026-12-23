# Part 1: character configuration and application to Deck of Doom

> **Historical project-code checkpoint:** the comparison/status table below reflects an earlier Deck of Doom snapshot (Godot 4.2 metadata, save version 3 and left-rail navigation). It is not the current implementation specification; see `WHOLE_GAME_DESIGN_AND_IMPLEMENTATION_STUDY.md` and `README.md` for current project facts. The pinned Black Deck source observations remain scoped to their recorded reference revision.

## Scope and confidence

Reference `black_deck_re` pinned revision `16d344fad82b741779e8fe5505907d87e524aaca`. This pass traces the exported C# character/config architecture, searches extracted JSON and samples binary/config leads, compares our existing GDScript and proposes an original migration. It does **not** recover individual Black Deck card stats or live runtime execution. `[Declaration]` means a C# type/field/method exists, `[Search]` records the exact scan, and `[Project]` is our own proposed design. Stubbed decompiled methods are not actual empty game behavior. Paths are relative to reference root unless explicitly referring to Deck of Doom.

## 1. What holds a character definition?

- `[Declaration]` `unity-scripts/BlackDeck.Config/BlackDeck/Config/CardConfig.cs` inherits `BaseConfig`, which inherits Unity `ScriptableObject` (`BaseConfig.cs` in the same directory). It declares serialized fields for `cardName`, `cardImage`, `cardImageUrl`, faction (spelled `fractionType`), rarity, card type, attack type, target count/pattern, class, power points, base strength, strength modifier, accuracy, spell block, critical and anti-critical values, resurrection count, availability times, tags, four ability lists and ascension data. `unity-scripts/BlackDeck/BlackDeck/IConfigCard.cs` exposes this as an interface. Property defaults in this export are stubs, not real zero/None values.
- `[Declaration]` `unity-scripts/BlackDeck.Config/BlackDeck/Config/AbilitiesObjects.cs` contains a level, ascension and list of `AbilityBaseObject`; `IAbilitiesObjects.cs` also exposes an ID. Ability slots and thresholds are schema, not proof a given character has all four slots or how a lookup chooses entries.
- `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IConfigAscension.cs` exposes a strength multiplier and accuracy/spell-block/critical and anti-critical modifiers. The actual values and arithmetic order are not known.
- `[Declaration]` enums in `unity-scripts/BlackDeck.Core/BlackDeck/ConfigEnums.cs` separate card type, rarity, rank, class, faction and attack type/pattern. A human, animal, monster or construct portrait does not imply any particular class or skill.

## 2. Where are definitions collected and looked up?

- `[Declaration]` `unity-scripts/BlackDeck.Config/BlackDeck/Config/CardsConfigs.cs` is a `BaseConfig` with a serialized `List<CardConfig> cardsConfigs`; it implements `IConfigCards`. This is a container shape, not the exported values of that list.
- `[Declaration]` `GlobalConfig.cs` in the same directory holds separate `CardsConfigs` fields named bosses, heroes, units, transformations, campaign special units, tower special units, gods and altars, plus an ability configuration. `unity-scripts/BlackDeck/BlackDeck/IConfigGlobal.cs` exposes corresponding config collections. These categories do not prove each item is a collectible/summonable owned card.
- `[Declaration]` `ModuleConfigCards.cs` declares ID and lower-ID dictionaries, plus boss/hero/unit/special/transformation/god/altar dictionaries and a combined list. It declares `SetCards`, `AddCardData`, `GetCardData` and lookup helpers. The checked C# method bodies are stubs, so dictionary population, category precedence, lower-case policy, duplicates and fallback behavior remain unverified.
- `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IConfig.cs` exposes the `Cards` module and other feature configs. `unity-scripts/BlackDeck.Config/BlackDeck/Config/ModuleConfig.cs` declares both `Initialize(IConfigGlobal, Func<bool>)` and an async `Initialize(IDictionary<string, Entity>)`, plus `ParseGlobalConfig`. The async C# state-machine bodies are blank in this export; signatures alone do not establish which initialization path is used in a running build.

A **plausible relationship based on types**, not a verified call trace, is:

`entity/config input → GlobalConfig → CardsConfigs lists → CardConfig definitions → card-ID lookup → owned/deck/battle representations`.

Each arrow still needs a reliable call-site or runtime trace before being labeled actual behavior. In particular, do not claim all character data is remote, missing, or contained in a specific network endpoint.

## 3. Serialized entities and data search

- `[Declaration]` `unity-scripts/BlackDeck.Config/BlackDeck/Config/EntitySerializer.cs` declares initialization with collections of `Core5.Entity`, reflection field maps, object/reference creation and `ToObject` methods. `unity-scripts/Core5.Entity/Core5/Entity.cs` declares a protobuf entity, keyed values, stream reading and JSON conversion. `ModuleConfig` has an `IDictionary<string, Entity>` initialization path. These are strong leads for a serialized-config path, but the declarations do not prove where the runtime obtains the collections, their exact field-hash algorithm, or that this path supplies every card in every build.
- `[Search]` Recursively traversed all parsed structures in **2,758 of 2,758 `data/*.json` files**, checking exact case-sensitive keys `cardName`, `cardImage`, `fractionType`, `attackAbility`, `passiveAbility1`, `strengthMod`, and `summonPanelConfigs`. No matching keys were found. This is a targeted key search, **not** a search of all serialized representations, alternative names or non-JSON files.
- `[Search]` The export contains 65 `data/*.bytes` files. Inspection of names/short prefixes identified network/settings/localization/profanity lists, sprite skeletal data and other binary/JSON leads. `saykit_blcdcka_1.35.12.bytes` parsed as JSON with ads/game-settings/runtime/settings top-level keys; a case-insensitive raw text search found none of `cardName`, `cardImage`, `fractionType`, `attackAbility`, `Archer_Default`, `Golem_Default`. This does not prove no character configuration is nested under other keys or encoded elsewhere. We did not query any network endpoint.
- `[Search]` `data/Cards.json` is Unity sprite/atlas metadata in the sampled export, not a readable card-config table. Artwork filenames such as `images/Golem_Default.png` and `images/Archer_Default.png` identify assets, not confirmed card IDs or localized names.
- `[ISIL sample]` `source-code/cpp2il_isil/IsilDump/BlackDeck.Config/BlackDeck/Config/ModuleConfig.txt` includes an async `ParseGlobalConfig` wrapper and a separate `ModuleConfig_NestedType__ParseGlobalConfig_d__148.txt` exists. `EntitySerializer.txt`, `ModuleConfigCards.txt` and `BlackDeck.Data/BlackDeck/Data/DeckCard.txt` contain lengthy native/ISIL dumps. Only method headers/size/call counts were sampled here; indirect calls, mapping and async flow were **not** reconstructed. A count of unsupported operations alone would not validate the result. Do not treat the wrapper as the whole parser.

**Remaining gap:** exact source/persistence of the config entities, full roster and portrait-to-definition IDs, actual per-character values, availability, skills and progression. We must inspect serialized bundles/metadata and resolve the async parser and lookup call sites, then compare against recorded behavior where possible.

## 4. Character definition → owned card → derived deck card → combat

- `[Declaration]` `unity-scripts/BlackDeck.Data/BlackDeck/Data/DataModelCard.cs` stores owned `id` separately from `configId`, plus experience, level, rank, ascension, ability levels, equipment and foil. JSON and protobuf-named properties are declared. This is a model shape, not proof of persistence guarantees or an exact save migration.
- `[Declaration]` `unity-scripts/BlackDeck.Data/BlackDeck/Data/DeckCard.cs` declares construction from a card model, battle team and optional stage/mode data, alongside base/effective stats and named trait/skin/skill/artifact/town-hall/arena contributions. `UpdateStats` and `CheckAbilities` have empty C# bodies. It is **not** possible from those field names to recover the order, arithmetic, caps, or differences by mode.
- `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IBattleCard.cs` adds battle-card IDs/slot/state; `IBattleCardState.cs` has current/max strength and combat flags. Card UI has HP-related fields. We do not know whether strength and attack are equivalent, separate, or related by a formula in every context.
- `[Declaration]` `IFeatureCardCollection.cs` has creation overloads using saved data or stage data. A stage enemy may be built from configuration rather than being a player's owned instance. Exact initialization and ownership policies remain unverified.

**Consequences:** configuration identity, owned-copy identity, deck membership, computed stats and transient combat state should be distinct concepts in our own game. Do not mutate shared definitions as battle damage is applied. This is our implementation decision informed by the schema, not a claim about exact reference internals.

## 5. Deck of Doom today: concrete gap analysis

Files: `scripts/game_state.gd`, `scripts/battle.gd`, `tests/progression_smoke.gd`.

| Concern | Current code | Needed for original game |
|---|---|---|
| Definitions | Hard-coded `HERO` and `UNITS` dictionaries in GDScript. | Versioned, validated definitions and stable original IDs; data may be Resource or JSON, but choose one documented format. |
| Identity | Selected deck and equipment ownership use definition IDs. | Distinct owned-instance IDs so duplicate copies can have independent progression/equipment. |
| Stats | Single `strength`; `modified_card` applies project-specific flat plus percent-to-base; battle copies the dictionary. | Shared calculator with explicit rules, separate immutable base/derived/transient values. HP/attack relationship remains a project decision until verified. |
| Skills | `element` and `passive` strings, simple hard-coded handling. | Definitions and battle effects with stable IDs, targets, triggers, durations and tested ordering; don't copy unverified values. |
| Gear | Three fixed artifacts; dictionary associates artifact ID to definition ID, upgrade 0–3. | Item instances/slot compatibility and safe moves after identity migration. |
| Save | Direct JSON write, save version 3, selected IDs and equipment mappings. | Explicit validated migration with backup/recovery policy and failure behavior. Existing `save()` is not proven atomic; `toggle_unit`/gear callers do not roll back failed writes. |
| UI | Current code still includes preloaded portraits and an earlier left-rail layout in `scripts/desktop.gd`; inspect before changes. | Bottom navigation and no unit/hero portraits for current pass, per user; placeholders and role/rarity/ability cues. |

Existing progression smoke tests protect current compatibility rules but do not prove reference behavior. Old Godot 4.2 tests do not establish target **Godot 4.7** compatibility or graphical correctness; `project.godot` currently declares 4.2 and requires separate review before any compatibility claim.

## 6. Proposed original schema and application

These fields and example values are **project design**, not copied Black Deck data. Start with varied original creature/construct/humanoid concepts, not just humans. No portrait generation/display during current pass; use empty frames, names and accessible icons.

### Definition record (immutable catalog)

```text
id: stable original definition ID
name_key, description_key: localization identifiers
kind: unit | hero | other explicitly supported kind
species_tags: list of original creature/construct/humanoid tags
faction_id, rarity_id, class_id: separate dimensions
base_stats: { strength: integer, ...only implemented stats }
attack_profile: { type, pattern_id, target_count }
ability_slots: { attack: [ability_ref], passive: [ability_ref], leader: [ability_ref] }
art_key: optional/empty for placeholder-only current pass
```

Validation: unique, nonempty stable IDs; known enum/registry values; finite, bounded numeric values; existing ability/pattern/faction references; supported and noncontradictory slot rules. Show a clear error and fail data loading safely rather than silently changing a player's cards. Do not add separate `hp` or `attack` formulas before deciding their meaning in our battle system.

### Owned instance record (persistent)

```text
instance_id: unique stable ID
character_id: definition ID
level, experience, rank, ascension: nonnegative validated progression
ability_levels: map keyed by supported slot/ability
item_ids_by_slot: equipment-instance references
```

Owned copies can share a `character_id` but not an `instance_id`. A deck references instances, not definitions; gear items must not be assigned twice. Definitions aren't modified when an instance levels up. In battle, build a derived snapshot from validated instance + catalog + mode, then track damage/effects separately. If stage enemies are not owned, create explicit transient instances rather than adding them to collection.

### Ability/gear and presentation integration

Ability definitions should be data-driven only for behavior we implement: trigger, legal targets, effect operation/value and duration with explicit update order. Reject unsupported operations at validation rather than silently ignoring them. Gear should alter the same shared derived-stat calculator used in collection preview and battle. An original visual archetype (creature, construct etc.) is independent of its class and does not restrict equipment by anatomy unless our data explicitly says so. VFX consume ordered events, not mutate card values on animation callbacks.

### Worked original design example — not reference data

`basalt_sentinel` could be an original stone construct, unit, tank, melee, default attack pattern, with an empty portrait placeholder. A **proposed** passive might grant a small shield at a documented turn boundary; the amount, chance, exact trigger, stacking and expiry must be chosen and tested before implementation. It is not the reference golem's actual class, ability or stats. Build other distinct original creature and humanoid concepts without copying any reference portrait.

## 7. Migration plan that preserves the existing project

1. Introduce a validated catalog interface and load the existing original definitions with unchanged values; retain `unit_by_id`/`card_by_id` adapters while consumers are migrated. Do not rewrite the visual layout during this data-only step.
2. Design save version 4 with explicit migration from version 3: create one owned instance for each existing starter definition and the hero, construct a **deterministic per-migration mapping** from old definition IDs to new instance IDs, map `selected` and equipment owners through it, and preserve stage progress, coins, settings and upgrade levels. Determine a collision-safe namespace and idempotency policy; do not repeatedly create copies on retry. Preserve unrecognized/incompatible data in a recoverable backup and specify what errors are shown rather than silently deleting it.
3. Write to a temporary file, verify and promote with a platform-appropriate backup/recovery strategy. Confirm actual rename/flush/error semantics on target systems; a temp-file plan is not itself proof of durable atomic saves. If persistence fails, do not claim ownership/equipment changes succeeded; implement tested rollback or save-before-commit.
4. Gradually migrate collection/deck UI and battle start to instance IDs; keep current compatibility rules until the new rule set and UI are ready together. Summon creates new instance IDs only through a tested grant transaction.
5. Add new original character definitions and one simple testable ability after schema, preview and battle calculations agree. Address diverse silhouettes in future original assets, while preserving current placeholder instruction.

This is a roadmap, not an implementation claim. Do not invent Black Deck numbers to fill missing fields.

## 8. Required tests and acceptance

- Catalog rejects duplicate IDs, missing ability/faction/pattern references, wrong types, unsupported effects, invalid numeric values and malformed input without mutating existing state.
- Two copies of the same definition retain distinct levels/equipment; a deck cannot use a nonexistent instance or the same instance twice unless a deliberate mode rule permits it.
- Migration of a representative v3 save preserves eight chosen IDs, hero, equipment owners/upgrades, coins, completed stages and reduced-motion preference; re-running migration is idempotent, malformed input is handled safely and failed writes leave a recoverable prior save.
- Same instance produces identical derived stats in preview and battle for the same mode; modifiers apply in a documented order; damage never mutates shared definition/owned data.
- Example ability validates targets and boundary timing, and tests cover stacking, expiration, source death, no target, RNG and repeated input as appropriate.
- Existing `tests/progression_smoke.gd` and battle/UI tests remain green after adaptation. Run on Godot **4.7**, with separate real desktop graphical tests; no such test was run during this research pass.
