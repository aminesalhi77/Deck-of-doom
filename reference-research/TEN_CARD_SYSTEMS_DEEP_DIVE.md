# Ten card systems — evidence and decision record

Reference snapshot: `16d344fad82b741779e8fe5505907d87e524aaca`. This pass individually read 12 feature interfaces (some already reviewed), selected declarations in 17 config files and two small request types. It did not recover production tables, execute the original client, reconstruct backend transactions or verify actual purchase/advertising behavior. Class and field names are evidence of a schema, not measured player-facing rules. See `../rules/CARD_ACQUISITION_COLLECTION_AND_MASTERY.md` for the corresponding proposed design and test cases.

## Cross-source ledger

Paths are relative to `unity-scripts/`; config type getters frequently return decompiler defaults. Statements below are limited to declarations, not verified control flow.

| Area | Source declarations cross-checked | Supports / does not support |
| --- | --- | --- |
| 1. Summon pools | `BlackDeck/BlackDeck/IFeatureSummon.cs`; `BlackDeck.Config/BlackDeck/Config/SummonConfig.cs`, `SummonProbabilityRaw.cs`, `DataSummonPanelConfig.cs`, `DataSummonItem.cs`, `DataSummonCard.cs`, `SummonCardsRaw.cs` | Rate/pool/price/weight/first-cycle and guarantee-related API or fields exist. No actual rates, normalization, pity mechanic, cycle interpretation, purchase rule or result ordering is established. |
| 2. Fragment redemption | `IFeatureFragmentSummon.cs`, `FragmentSummonRequest.cs`; config `FragmentSummonConfig.cs`, `FragmentSummonCardConfig.cs` | Card/shard/price/limit mapping is modeled; actual prices, limits, currency substitution and transactional behavior remain unknown. |
| 3. Collection identity/capacity | `IFeatureCardCollection.cs`, previously reviewed `IDataModelCard.cs` | Separate hero/unit capacity and owned-instance interfaces exist; no capacity values, overflow policy or unique-card restriction follows. |
| 4. Deck membership | `IFeatureDecks.cs`, prior `IDeckCard.cs` | Mode deck IDs, leader lookup, card membership and copy/change interfaces exist. Reuse, ordering, exact composition and card protection policies remain unknown. |
| 5. Account card cap | `IFeatureCardLevelCap.cs`; `TownHallCardLevelsCapInfoConfig.cs` and previous `IConfigCardUpgrade.cs` | Current/next card-cap APIs and rarity-named bonus fields exist; no table values, multiplier or progression dependency is proved. |
| 6. Traits | `IFeatureCardTraits.cs`; `ConfigTraits.cs`, `ConfigTraitLevel.cs` | Eligibility, sacrifices, prices and trait fields are modeled; exact eligibility and effects remain unresolved. Epic/legendary-named lists alone do not establish exclusive support. |
| 7. Foil | `IFeatureFoil.cs`; `ConfigFoil.cs`, previous `ConfigFoilLevel.cs` | Upgrade/reset/price and essence-return queries exist; actual refunds, values, availability and time are not established. |
| 8. Fusion | `IFeatureFuse.cs`; `FusionConfig.cs`, `FuseCardConfig.cs`, `FusionConfigSlots.cs` | Recipe slots name card ID/level/rank/ascension; selection, limit and time-related fields exist. Actual recipes, times, ingredient consumption and cap semantics remain unknown. |
| 9. Auto-equip | `IFeatureAutoEquipDeck.cs`; previous equipment collection/set config and `IFeatureLevelUpEquipment.cs`, `LevelUpEquipmentRequest.cs` | Auto-equip/undo, item upgrade, cost/preview/chance-key query are declared. No scoring function, success odds, failure policy or undo guarantees are established. |
| 10. Conversion/resources | `IFeatureCardConverter.cs`, `IFeatureResources.cs`; `ConverterConfig.cs`, `ConverterItemConfig.cs` | Conversion amount/price and resource input/output types are modeled; actual economy, reward amounts, authority and timing are unknown. |

## Reasoning checkpoints

1. A method such as `GetSummonDropRates` or `GetGuaranteedSummonRarity` proves only that an interface exposes a query. Without tables/callers and usable implementation, it is not evidence of percentages, when guarantees apply, or whether they apply to all summon types.
2. `DataSummonItem`'s `firstCycleMultiplier` and weight lists are not sufficient to infer pity, a first-draw bonus, or uniform draws. `GetFirstCycleIndex` and `GetRandomIndex` are stubbed in C#.
3. Separate trait and foil config classes show feature decomposition, not that every card can use them. An enum entry or list label does not establish live availability or monetization.
4. `FusionConfigSlots` fields describe possible recipe constraints; they do not tell us whether selected inputs are consumed, returned, protected or checked server-side.
5. A pair of preview and execute methods does not establish that reference execution is atomic or that the preview stays valid. Our transaction design must make those guarantees explicitly if adopted.
6. `LevelUpEquipmentRequest` contains equipment ID and optional card ID; it does not contain an explicit upgrade-option field even though a feature method takes an `EUpgradeOption`. No conclusion follows about how that option is conveyed or processed; trace call sites and requests before asserting it.
7. Current Deck of Doom only has fixed card definitions and simplified artifact ownership/upgrades; these ten systems are not established as implemented. See `CARD_PROGRESSION_EQUIPMENT_DEEP_DIVE.md` for the current code audit.

## Follow-up

- Trace summon, fragment, fusion and conversion request/result types into actual data handlers; inspect call sites and compare alternative exports/ISIL. Track unsupported instructions and unresolved calls.
- Locate and verify actual game-config tables (not sprite metadata, ad SDK files or stale legacy configs). Record source version and whether data is local or remotely supplied; do not access endpoints or execute reference code.
- Validate trait/foil/account-cap schemas, resource overflow and equipment ownership/undo. Keep project choices and reference-derived facts separate.
