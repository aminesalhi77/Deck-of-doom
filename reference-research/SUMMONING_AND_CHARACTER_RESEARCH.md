# Summoning and characters: C# evidence and project design

Reference revision: `16d344fad82b741779e8fe5505907d87e524aaca` in `game-ref`. This is research for an original GDScript game, not a promise of exact reproduction. Reference C# is decompiled and many implementation bodies are empty/default-return stubs: a declaration establishes a data shape or possible operation, not its runtime behavior. Sections labeled **Project design** are proposals, not verified reference rules. Paths are relative to the reference root.

## 1. What is a character in the reference data model?

The schema distinguishes three useful layers:

1. **Character definition**: `unity-scripts/BlackDeck.Config/BlackDeck/Config/CardConfig.cs` and `unity-scripts/BlackDeck/BlackDeck/IConfigCard.cs` declare an identifier/name, image references, `FractionType`, rarity, card type, attack type, attack target count/pattern, class, power points, strength and several combat statistics. The definition also has tags, attack/two passive/leader ability lists and ascension information. These are fields, not actual configured values.
2. **Owned card instance**: `unity-scripts/BlackDeck/BlackDeck/IDataModelCard.cs` contains `Id`, `ConfigId`, rank, level, XP, ascension, ability levels, equipment and foil level. This separation supports tracking multiple owned copies independently; it does not by itself prove any particular duplicate policy.
3. **Deck/battle representation**: `unity-scripts/BlackDeck/BlackDeck/IDeckCard.cs` exposes both owned data and config, calculated/base stats, leader flag, team and abilities. `IBattleCard.cs` adds a battle identifier, slot and mutable state. Some deck cards can be created from stage configuration rather than owned collection data (`IFeatureCardCollection.cs`). Different IDs/lifetimes are useful to model, but precise reference identity/ownership rules need more investigation.

### Categories and attack vocabulary

`unity-scripts/BlackDeck.Core/BlackDeck/ConfigEnums.cs` declares:

- `CardTypes`: Unit, Hero, Boss, DungeonBoss, GuildBoss, God, Altar (plus `None`). These enum names do **not** mean every category is summonable or owned.
- `CardClassType`: Tank, Mage, Warrior, Support, Rogue (plus `None`). Class names alone do not prove combat roles or targeting.
- `AttackTypes`: Melee, Ranged, Flying, Magic. Attack pattern separately names Default, Cross, LineVertical, LineHorizontal, Random and All. These are possible configured labels, not proof of how each selects targets or handles retaliation.
- `FractionType` (the source's spelling) lists Desert, FarLands, GreatForest, Kalam, LostCoast, Necropolis, Outsiders, StormMountains, Swamplands and Wasteland (plus sentinel values). This is an enum inventory, not proof all factions are playable/available in this build, their actual units, or special faction advantages.
- The rarity schema in the same file is separate from rank, and the summon-specific enum distinguishes unit and hero rarity categories plus `LegendaryFeatured`. Category names alone do not establish weights or eligibility.

**Project design:** create original factions and characters rather than copying reference names, art, or character identities. Represent role, faction, rarity, attack behavior and ability data independently so they can be balanced. For now respect the existing instruction **not to generate or display hero/unit portraits** during the current improvement pass: use empty frames, names and clear iconography. Characters and gameplay can still be modeled as data.

### Stats and abilities

`IConfigAbilityBase.cs` declares tags, icons, trigger types, target type/filter/priority, target count, turn/trigger limits, duration, chance, accuracy checks, values and death-removal. `IDeckCard.cs` exposes modifiers named for traits, skins, skills, artifacts, town hall and arena. These fields imply the reference can model varied effects and stat contributions, but do not show calculation order, every supported combination, or actual numerical data. In our game use one tested stat calculator and data-driven effect definitions; separately specify operation order and source ownership. Never invent reference percentages based on property names.

`IFeatureCardCollection.cs` exposes unit and hero pool counts and maxima and operations to obtain card previews for progression. Separate count fields don't reveal real capacity, overflow handling, or whether all types have distinct limits.

## 2. Normal summoning: declared components

### User-facing structure

- `unity-scripts/BlackDeck.UI/BlackDeck/UI/SummonButtonsPanel.cs` declares single and ten summon buttons and constants 1 and 10. It also has ad, shard/chip, gem-related and insufficient-resource UI declarations. Their availability varies or may depend on config; the stubbed bodies cannot tell us when.
- `unity-scripts/BlackDeck.UI/BlackDeck/UI/SummonWindow.cs` declares tabs, a fragment panel, featured/live-event panels, guaranteed-counter UI, skip control, a 3D chip widget and single/ten result views. It declares methods named `OnSummon`, result setup, skip, and back. This supports the existence of these UI components, not a fully established sequence, guarantee, or timing.
- `SummonOneCardResult.cs` and `SummonTenCardsResult.cs` in the same UI directory declare separate result presentations and skip methods. The ten-card view names hide/show cards/skip/show UI states. Their default-return/stub bodies do not tell us exact reveals or order.
- `unity-scripts/BlackDeck/BlackDeck/IFeatureSummon.cs` declares possible-card and drop-rate queries, one/ten price queries, chip currency, optional chip/gem purchase, and a summon operation. Query names distinguish raw and multiplied rates; their actual computation is not recovered.

### Requests, result and data

- `unity-scripts/BlackDeck/BlackDeck/Data/SummonCardRequest.cs`: `SummonType`, `Amount`, `IsChipsAndGems`, `IsRewardAd`, `EventId`, optional `TutorialStageId`. These are request fields; the declarations do not establish validation, execution order or whether each field is currently enabled.
- `unity-scripts/BlackDeck/BlackDeck/Data/SummonCardResult.cs`: a list of `SummonCardItem` and a summon-index history dictionary. `unity-scripts/BlackDeck/BlackDeck/SummonCardItem.cs` references an `IConfigCard`. Neither alone proves when an owned instance is persisted.
- `unity-scripts/BlackDeck.Data/BlackDeck/Data/SummonCardRequestHandler.cs` declares main handling, chip/gem and gem spending methods, tutorial/simple summon paths, RNG and time arguments in internal signatures. **The checked C# bodies are stubs:** we cannot infer transactional guarantees, RNG sequence, validation or exact flow from their names.
- `unity-scripts/BlackDeck.Config/BlackDeck/Config/DataSummonPanelConfig.cs` stores a panel name, items, price and ten-price. `DataSummonItem.cs` declares a summon-rarity category, card IDs, indexed weights, a first-cycle multiplier and RNG-taking index queries. `SummonProbabilityRaw.cs` declares rarity, `firstCycleMult` and a probability array; `SummonCardsRaw.cs` declares rarity and card IDs. These show a schema for weighted selection and possible cycle-dependent behavior, **not** the actual rates, indices, guarantees or definition of a cycle. Getter defaults in the C# dump are not real configured zeroes.
- `SummonConfig.cs` in the same config directory declares panels, events, card enumeration and `GetGuaranteedSummonRarity`. Alongside the UI counter this is evidence of guarantee-related components, but **not evidence that all summons have pity**, or of its threshold/reset rule.

### Important open questions

Which summon types are active; exact pools, rarity probabilities and per-card odds; whether ten summons differ beyond price/presentation; how indexed weights and cycle multipliers work; whether guarantees apply across banners; duplicate conversion; resource spending/failure behavior; storage/network authority; collection-full handling; and which event modifiers affect displayed versus actual odds. Each needs real data and dependable handler traces or verified gameplay, not assumptions.

## 3. Fragment and other summon systems

- `unity-scripts/BlackDeck/BlackDeck/FragmentSummonRequest.cs` carries a `CardId`. `IFragmentSummonCardConfig.cs` declares card ID, rank, shard price/source, limit, rarity-pool and tradable fields. `IFeatureFragmentSummon.cs` exposes fragment-related counts, prices and card queries. Actual per-card requirements, whether rank has an effect, the meaning of `tradable`, and use/reset of limits remain unknown.
- `unity-scripts/BlackDeck.Data/BlackDeck/Data/FragmentSummonRequestHandler.cs` has a handler declaration but the checked body is a stub; do not assume fragment debit and granting are atomic in the reference.
- Separate `ConfigGodsSummon*`, `FeatureGodsSummon` and `GodsSummonWindow` names exist in the export. They indicate separate god-summon-related components, not their rules or inclusion in the normal pool. Investigate separately before designing a matching mode.

## 4. Reference presentation assets and limitations

The export includes `models/SummonWindow.glb`, `SummoningGatesWindow.glb`, `SummoningResultWindow.glb`, regular/elite/hero/premium `Summon3dChipEnvironment_*.glb` and drop-rate/guarantee popup models. Audio includes `audio/SummonChipFull.ogg`, `SummonGatesReady.wav`, `SummonGatesStart.wav`, and `SummoningInGame.wav`. Filenames and models alone do not establish animation, soundtrack, sequence, appearance in the live game or license to reuse assets. Use them as research leads; build original UI, VFX and audio. Do not import reference portraits.

### Where are actual character names and probabilities?

A limited automated scan of **2,758 `data/*.json` files**, checking only top-level keys `cardName`, `cardImage`, `fractionType`, `summonPanelConfigs`, `firstCycleMultiplier`, `summonProbability` and `shardPrice`, found none. This does **not** prove the data is absent: it could be nested, named differently, serialized elsewhere, bundled, or remote. Sampled `data/Cards.json` and `data/SummonGuaranteedDrop.json` contain Unity sprite/atlas metadata, not readable card/odds tables. Sampled `data/saykit_localization_en.bytes` is a SayKit consent-localization file, not a character catalog. No full roster, actual banner prices or probabilities were recovered in this pass.

## 5. Original GDScript implementation proposal

The following is an engineering plan, not observed reference behavior. Existing `scripts/game_state.gd` uses fixed definitions/selection and direct JSON persistence; it is not yet an owned-instance collection or a summon economy.

### Data model

- A character definition with a stable original ID, localized name, category, faction, rarity, class, base stats, attack profile and ability IDs. Balance tables must be explicit and validated; no copied reference identities.
- An owned-card instance with a unique instance ID, definition ID, progression and equipment. Identical definitions may appear on multiple independent instances. Keep battle snapshots separate from persistent ownership.
- A banner definition with ID, availability, currency, price for supported counts, eligible entries/weights, display rates and any explicitly designed guarantee. Version each banner configuration. Fragment recipes, if adopted, declare their own currency, requirement and limit.
- A collection view offering filters, inspection, compare and progression previews. Use no hero/unit portraits for the current pass; placeholders must still convey names, rarity, role and accessibility labels.

### Proposed summon transaction and UX

1. Show banner, possible characters, published rates, exact price and available balance before confirmation. Do not imply a guarantee unless this banner's validated configuration actually defines one.
2. Validate banner/version, unlocks, count, currency, nonempty weighted pool, valid weights and collection policy. If input is stale or insufficient, reject without spending.
3. Under a transaction boundary, determine all results with an injected random source, debit exactly once, create unique owned instances, update counters if used, and persist the complete new state. Implement rollback/recovery before describing the operation as atomic. Retrying the same request must not grant twice: use an operation ID and persistent receipt if the architecture supports retries. Define crash recovery explicitly rather than relying on a direct JSON write.
4. Reveal the already-committed result through skippable original VFX/audio and portrait-free placeholders; skipping/closing the reveal must not change RNG or grant again. Provide result history or a recovery view after interruption.
5. Fragment redemption follows the same validation and persistence safeguards; define limits, duplicate handling and inventory-full behavior explicitly before implementation.

This is a design target, **not a statement that the current project already has transactions, receipts, atomic persistence, server authority or summoning**. Multiplayer/purchases/ads are not required for the initial offline PC implementation. If real-money offers are ever added, disclose odds and meet applicable platform and jurisdiction rules; do not imply current support.

### Tests required

- Definition IDs resolve; duplicate pulls create different owned IDs; no failed transaction changes balance, inventory or counters.
- Fixed-seed deterministic selection in tests; invalid, negative, nonfinite or all-zero weights are rejected. Verify displayed and effective odds match for the current rules; use statistical tests with non-flaky tolerances only as a supplement to exact cases.
- One/ten results, affordability, banner expiry/config change, duplicate requests, full collection, interruption during persistence, retry after restart and reveal skip/close.
- Any configured guarantee boundaries, reset, banner scoping and modified rates. If no guarantee is configured, UI never advertises one.
- Fragment recipe cost/limit and insufficient shards; all failures leave state unchanged. Verify original character filtering, progression and duplicate instance identity.
- Desktop mouse/keyboard, readable empty frames, reduced motion and Godot 4.7 graphical testing; a headless result alone is not visual validation.

## 6. Next research steps

1. Locate actual card and summon configuration provenance by tracing config loading and any bundles; inspect nested/other serialized formats, not filenames alone.
2. Examine individually recoverable handler ISIL and original call sites for spend, result creation, grant and persistence; log unsupported instructions rather than guessing.
3. Trace available characters by definition/source through collection, deck setup and battle; map abilities only when real config values are located.
4. Inspect summon/fragment UI model hierarchy, transitions, VFX and audio without distributing reference art. Keep this separate from confirmed mechanics.
5. Decide original roster and economy values with explicit project labels; do not block early battle development on unrecovered reference numbers.
