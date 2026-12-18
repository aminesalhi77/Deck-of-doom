# Part 4: summoning execution and Deck of Doom design

Reference revision: `black_deck_re` commit `16d344fad82b741779e8fe5505907d87e524aaca`. This report examines normal summons, fragment redemption, god-summon-related data, event modifiers, UI/reveal and the transaction architecture needed for an original PC game. It is **not** a claim that reference probabilities, pity rules or ownership transactions have been fully recovered. `[Declaration]` means an exported C# type/field/method exists; `[ISIL observation]` is a narrow observation from the native/ISIL export; `[Project]` is a deliberate design for Deck of Doom. Empty/default-return decompiled C# method bodies do not describe actual runtime behavior.

The previous overview is `SUMMONING_AND_CHARACTER_RESEARCH.md`; the current investigation goes deeper into what can and cannot be inferred from the referenced request, config, RNG, counter and UI structures. Paths below are relative to the reference repository unless identified as Deck of Doom files.

## 1. First separate three meanings of “summon”

1. **Collection/banner summon:** requests one or more results from a configured pool, apparently using a specified price source. Evidence: `unity-scripts/BlackDeck/BlackDeck/Data/SummonCardRequest.cs` and `unity-scripts/BlackDeck/BlackDeck/IFeatureSummon.cs`.
2. **Fragment redemption:** a card ID and fragment-related recipe/count/price/limit APIs. Evidence: `FragmentSummonRequest.cs`, `IFragmentSummonConfig.cs`, `IFeatureFragmentSummon.cs` under `unity-scripts/BlackDeck/BlackDeck/`.
3. **In-battle summoned card:** an ability object with summon count/card/source/side-related fields. Evidence: `unity-scripts/BlackDeck.Config/BlackDeck/Config/AbilitySummoningObject.cs`. This is a battle effect and must not accidentally add a permanent owned card.

A separate gods-related summon feature also exists (`IFeatureGodsSummon.cs`, `IConfigGodsSummon.cs`). Different API names do not establish how their currencies or outcomes are balanced against normal banners.

## 2. Normal banner: data model

### Banner, prices and category pool

- `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IDataSummonPanelConfig.cs` exposes a name, list of `IDataSummonItem`, a price and a ten-price. `unity-scripts/BlackDeck.Config/BlackDeck/Config/DataSummonPanelConfig.cs` declares corresponding serialized fields and JSON names. A ten-price field supports a separately modeled price; it does not prove it is discounted or that all banners offer it.
- `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IDataSummonItem.cs` exposes a summon-rarity category, weighted indices, first-cycle multiplier, weight sum and a card-ID list. It declares first-cycle/random-index queries and a chance query. `ISummonIndex.cs` exposes a weight and index. `DataSummonItem.cs` is their config-side implementation, but its exported C# getters/methods are stubs.
- `[Declaration]` `SummonProbabilityRaw.cs` has rarity, `firstCycleMult` and a probability array; `SummonCardsRaw.cs` groups card-ID strings by rarity. Those are input shapes, not actual probabilities or evidence that every item in a category has an equal chance.
- `[Declaration]` `IFeatureSummon.cs` exposes possible-card lists, raw drop rates, multiplied drop rates, current drop rates, chip currency and one/ten/custom prices. `unity-scripts/BlackDeck.Feature/BlackDeck/Features/FeatureSummon.cs` has a raw-chance cache and chance-related methods. No checked method establishes how rates are normalized, which modifiers apply, or whether the displayed result reflects every condition.
- `[Declaration]` `unity-scripts/BlackDeck.Core/BlackDeck/ConfigEnums.cs` distinguishes unit and hero rarity categories, plus `LegendaryFeatured`. This is a vocabulary of categories, not the availability or drop rate of any one card.

### Indexed history and first-cycle data

`unity-scripts/BlackDeck.Data/BlackDeck/Data/DataModelIndexSummon.cs` contains a summon type and list of indices, with `SetSummonIndex`/`GetSummonIndex` signatures keyed by a summon-rarity enum. `SummonCardResult.cs` contains a `SummonIndexHistory` dictionary. This supports the existence of indexed state/history structures. It does **not** establish their exact meaning, how they advance, whether they form a pity system, or whether counters persist across banners/events.

`[ISIL observation]` `source-code/cpp2il_isil/IsilDump/BlackDeck.Config/BlackDeck/Config/DataSummonItem.txt` contains a `GetFirstCycleIndex` section that names a call to `GetRandomIndex`. The same section includes unsupported conversion/comparison instructions and an `Invalid` jump target. The function's output, multiplier interpretation and first-cycle semantics therefore cannot be safely reconstructed from this fragment. The `GetRandomIndex` and `GetChance` sections also contain unsupported instructions. Do not convert exported `return 0` stubs into zero odds.

### Events and featured content

`unity-scripts/BlackDeck.Config/BlackDeck/Config/DataSummonEvent.cs` declares an ID, date/cycle/duration fields, card groups, weights, one/ten prices and group-chance-related fields. `DataSummonEventProgress.cs` declares an active flag and end time. `SummonWindow.cs` includes featured/live-ops, increased-chance and guaranteed-counter UI components. This supports **modeled event-specific data and UI**, not verified schedules, modifiers, exact probabilities or which conditions update the counter. A `GetGuaranteedSummonRarity` declaration and guarantee UI do not establish universal pity.

## 3. Request, selection and result: evidence versus unanswered behavior

### Request and interfaces

`unity-scripts/BlackDeck/BlackDeck/Data/SummonCardRequest.cs` carries:

- `SummonType` and `Amount`;
- chip/gem and rewarded-ad-related flags;
- `EventId` and optional tutorial stage.

`SummonCardResult.cs` exposes summoned items and indexed history; `unity-scripts/BlackDeck/BlackDeck/SummonCardItem.cs` references an `IConfigCard`. These fields do not by themselves reveal the persistent owned-card ID, when balance changes, or how a request is retried. Its `OperationId` getter is a decompiler default-return stub: do **not** infer the real operation ID is null or that retries are safe/unsafe from it.

`unity-scripts/BlackDeck.Data/BlackDeck/Data/SummonCardRequestHandler.cs` declares `HandleRequest`, chip/gem spend methods and separate tutorial/simple summon methods, with RNG/time-related parameters in internal signatures. `[ISIL limitation]` In the accompanying `SummonCardRequestHandler.txt`, the inspected `HandleRequest` section contains 82 `NotImplemented` markers and `SummonSimple` contains 59; indirect calls also remain. We cannot reliably reconstruct validation, spending, generation, persistence, error recovery, online authority or order from those fragments. Numeric marker counts describe this dump, not a percentage of the algorithm recovered.

### Questions that must remain open

- What are the actual currencies, banner unlocks, real one/ten costs, pool contents and per-card probabilities?
- Does a ten-pull apply guarantees/discounts, process independent draws, or have special ordering? What is the counter's scope, reset and behavior on a multi-pull crossing a threshold?
- How are tutorial, temporary event, featured and multiplied rates composed, and how are rate changes reflected in the UI?
- When can duplicate cards occur; are they stored independently, capped, converted or sent elsewhere?
- What happens if the pool is invalid, a character configuration is missing, storage is full, the player leaves, a write fails or a request is retried?
- Which data is local/server-controlled? API names alone do not answer authority or security questions.

## 4. Fragment and gods systems

### Fragment redemption

`IFragmentSummonCardConfig.cs` exposes a card ID, rank, shard price, shard source, limit, rarity-pool and tradable fields. `IFragmentSummonConfig.cs` has a collection of recipes, rank list and universal-shard source field. `IFeatureFragmentSummon.cs` exposes fragment counts, price, card-ID/shard-ID lookups, a limit query and `Summon(cardId)`. `FragmentSummonRequest.cs` carries a card ID.

`[ISIL limitation]` The `FragmentSummonRequestHandler.txt` `HandleRequest` section has 65 unsupported-instruction markers. These declarations do **not** establish whether universal fragments are substitutes, the actual recipe amounts, how limits reset, whether duplicates are allowed, or whether debit/grant is atomic.

### Gods-related summon

`IFeatureGodsSummon.cs` declares a summon method with amount, resource and price, and one/ten gem-price queries. `IConfigGodsSummon.cs` exposes drop types, exist/not-exist item lists and RNG-driven item/amount queries. `DataHandlerGodsSummon.cs` declares shard-related and tutorial helpers. These names point to a separate configuration path, but do not prove actual god acquisition odds, grant amounts, eligibility or a universal conversion rule.

## 5. User interface, reveal and audio evidence

`unity-scripts/BlackDeck.UI/BlackDeck/UI/SummonButtonsPanel.cs` declares `summon1Button`, `summon10Button`, ad-related controls, chip/gem UI and not-enough-resource handling. `SummonWindow.cs` declares tabs, fragment panel, featured/event state, chance counter, a skip control, result presenters and 3D-chip-related fields. `SummonOneCardResult.cs` and `SummonTenCardsResult.cs` expose setup/show/skip; the ten-result state enum names hide, show cards, skip and show UI. Method bodies are stubs, so do not infer exact choreography or guarantee availability.

Reference file names include `models/SummonWindow.glb`, `SummoningGatesWindow.glb`, `SummoningResultWindow.glb`, `Summon3dChipEnvironment_Regular.glb`, `_Elite.glb`, `_Hero.glb`, `_Premium.glb` and audio `SummonChipFull.ogg`, `SummonGatesReady.wav`, `SummonGatesStart.wav`, `SummoningInGame.wav`. These are identifiers only; no animation or sound was played in this pass and no reference assets were added to the project. The user's previous test-image comparison was skipped, so no portrait candidate was saved or approved.

**Project UX:** an original, readable summon screen with bottom navigation, clear prices, current balance, pool and conditional odds, a skippable reveal and result history. During this pass use names, empty frames and accessible rarity/role indicators—not hero or unit portraits. Let simulation commit before reveal; animations cannot alter the result. Don't add ads, real-money payment, live ops or always-online requirements merely because the reference has related interfaces.

## 6. Deck of Doom: current starting point

`/home/user/Deck-of-doom/scripts/game_state.gd` currently uses fixed starter definitions and selected definition IDs. It has no summon service, banner pool, owned-copy inventory, persistent summon history, fragment recipes or idempotent grant transaction. Save version 3 directly writes JSON; it is not proven crash-safe. Existing equipment is associated with definition IDs. Do not market these proposed systems as already implemented. See Part 1's character-identity and Part 3's equipment-migration plans before adding summons.

## 7. Project design: definitions, inventory and rates

### Data model — proposed, not Black Deck values

A validated `BannerDefinition` can contain:

```text
banner_id, version, name_key
availability_policy, allowed_counts, currency_id, price_by_count
pool_entries: [{character_definition_id, weight}, ...]
guarantee_policy: none or a separately versioned explicit rule
reveal_theme_id, rate_disclosure_key
```

A character definition has an original stable ID; every granted owned card receives a **new instance ID** and points to that definition. An event/banner modifier is an explicit data transformation, not a hidden UI-only percentage. Store the version of the banner/rules used in each committed receipt. Reject unknown cards, duplicate entry IDs (unless a clearly specified merge policy exists), invalid types, negative/non-finite weights, zero total weight, invalid prices, unsupported counts and unavailable currencies before starting an operation. Avoid presenting a list of possible outcomes as a list of guaranteed results.

### Worked probability example — for reasoning only

Suppose **our own hypothetical** banner contains three equally valid entries with integer weights 45, 35 and 20, total 100, no modifiers and no guarantee. A single draw has respectively 45%, 35% and 20% probability. If the first category actually contained multiple characters, individual probabilities would require an explicit per-character weighting rule; one cannot infer equal probabilities automatically. If draws are independent, the chance of at least one third-category result in ten draws is `1 − (0.8)^10 ≈ 89.26%`, not 10 × 20%. If a guarantee, no-replacement pool or event changes probabilities, that independence calculation no longer applies. **These figures are invented examples, not Black Deck or final Deck of Doom rates.**

For our implementation, prefer integer or fixed-point weights and an unbiased bounded random draw with clearly specified interval semantics. Probability display should be derived from the same validated effective pool used for selection; disclose conditional rules and rounding. Unit tests should verify boundary draws exactly; statistical simulation is only a supplemental sanity check. Persist or correctly restore RNG state when an operation fails, so failures cannot accidentally reroll committed results.

### Optional guarantee design — only if we choose to include one

A guarantee must explicitly specify counter scope (banner or shared group), qualifying results, whether the current pull counts, threshold boundary, forced pool, reset/rollover, multi-pull order and interaction with events. For example, **a hypothetical project policy** might say that after 49 consecutive non-qualifying committed draws in a specific group, the next draw is forced to a stated qualifying pool, then the counter resets; processing a ten-pull applies the rule sequentially. This is neither a reference rule nor a commitment that our game will have pity. Show the conditional odds and current counter; if no guarantee is configured, never advertise one. Test first eligible pull, the boundary, qualifying results before threshold, event changes and ten-pull crossing.

## 8. Project design: transaction, reveal and recovery

### Transaction lifecycle — implementation target, not existing behavior

1. **Quote:** present banner/version, count, effective prices, pool/conditions and storage policy. Give the quote an expiry or state revision if availability or balance can change.
2. **Validate:** recheck banner version/availability, account state, resource balance, count, pool validity and inventory capacity. Explicitly define whether a batch is all-or-nothing. Reject stale/invalid commands without changing currency, RNG, counters or inventory.
3. **Stage:** from a consistent snapshot, roll the entire batch with the selected rule/version, create distinct card instance IDs, compute any counter changes and prepare an immutable receipt. The RNG state, new IDs, counters, debit and new inventory must belong to the same intended commit; retrying the same operation ID returns the existing receipt rather than rerolling.
4. **Persist/commit:** write the complete new state through a tested temporary-file/backup/journal strategy; verify filesystem semantics and recovery on target platforms. If persistence fails, retain/recover the previous state and do not report success. A direct JSON write or a temporary filename alone is not a crash-safe guarantee.
5. **Present:** after a successful commit, reveal exactly the recorded receipt. If the window closes or the app restarts, the owned cards remain granted and the user can see the receipt/history. Skip, reduced motion and double callbacks cannot generate or grant cards again.

For a first offline single-player implementation, there is no reason to assume server authority or secure anti-cheat. An ordinary deterministic game RNG is suitable for reproducible **offline tests**, not a security guarantee for real-money or competitive draws. If online purchases or multiplayer are later introduced, design trusted authority, auditability, platform/legal compliance, security and recovery separately; do not claim client-only code provides those properties.

### Fragment redemption proposal

Define each original recipe's eligible character, required fragments, optional substitutes, initial level/rank, duplicate behavior, limit scope/reset and capacity policy explicitly. Validate and commit debit, new instance and limit update together using the same recovery guarantees. Keep combat-spawned units transient: no collection grant unless a separate reward transaction explicitly grants one.

### Visual and sound plan

Create original frame-only cards, ambient portal/chip VFX, light accents, one/ten result layouts, original sound cues and a clear skip. Provide keyboard/gamepad focus, color-independent rarity text, reduced flashes and reduced motion. UI can display a receipt even with no portrait. Study reference models and audio in context later; names alone are not evidence of actual animation timing.

## 9. Migration and implementation sequence

1. Add the Part 1 validated character catalog and unique owned-card instance IDs; migrate v3 saves without losing selected deck, hero, equipment, coins or settings. Keep existing compatibility behavior and starter collection.
2. Implement a versioned original banner config and deterministic unit-tested pool calculation. Begin with **no real-money purchases, no ads and no forced reference rates**.
3. Implement a transaction/receipt layer that can survive a save failure/restart without duplicated debits/grants. Validate backup and platform filesystem behavior; only then connect UI.
4. Connect one and ten summon controls to the same batch service. Reveal committed results with placeholder frames and original VFX; preserve receipt/history on close.
5. Add fragment recipes and an optional explicitly specified guarantee only when core ownership and recovery are proven. Add more modes/economy only after data and design decisions.

## 10. Required tests and failure cases

- **Catalog and pool:** missing/duplicate character IDs, malformed banner/version/currency, zero/negative/nonfinite weights, invalid counts and expired event. Reject without mutation.
- **Probability:** deterministic RNG boundary tests for weighted selection; independently calculate displayed rates from effective weights; distinguish category and individual-card rates. Test modifiers and guarantee conditions; a statistical smoke test does not replace exact tests.
- **Ownership:** repeated copies of one character have different IDs; batch IDs are unique and all refer to valid definitions; battle summons never pollute persistent inventory.
- **Resources and capacity:** exact/insufficient funds, locked banner, full storage and multi-pull crossing capacity. Explicitly test chosen all-or-nothing behavior and unchanged state on rejection.
- **Guarantee/counters:** if implemented, qualifying/nonqualifying draws, threshold off-by-one, scope, version/event changes, multi-pull crossing and persistence after restart; no guarantee UI where none exists.
- **Retry/recovery:** repeated click, same operation ID, stale quote, RNG restoration, failure before/during/after persistence and restart at each boundary. Assert exactly one debit/receipt/grant or fully restored pre-operation state.
- **Presentation:** skip/close/scene replacement/reduced motion and duplicate animation callback do not change balances, results, IDs, counters or RNG. History recovers an interrupted reveal.
- **Fragment recipes:** exact/insufficient amounts, substitutes only when configured, limit/duplicate behavior and partial-failure recovery.
- **Target platform:** run automated tests on Godot 4.7; separately verify real desktop UI/animation/audio and accessibility. No gameplay implementation or Godot tests were performed in this research pass.

## 11. Next reference research

Find real serialized banner/card tables through the config/entity provenance path, then recover actual weighting and request flow with supported tooling or reproducible gameplay. Inspect the original summon assets in motion and audio in context when possible. Trace mode-specific limits and full-storage handling without extrapolating from names or default-return stubs.
