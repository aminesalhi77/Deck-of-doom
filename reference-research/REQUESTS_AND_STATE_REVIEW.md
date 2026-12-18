# Requests, persisted state and battle outcomes — focused review

Source commit `16d344fad82b741779e8fe5505907d87e524aaca`. This pass individually inspected 17 files, spanning request/result shapes, four handler interfaces/bodies, and four data models/helpers. Data declarations reveal what can be submitted or stored, not which values are computed, accepted, persisted or authoritative. The handler bodies inspected are empty/default stubs. No network traffic, account data, actual saves, runtime assets, or backend behavior were examined.

## Observed data flow (structural evidence, not verified execution order)

1. `CampaignFinishBattleRequest` has chapter, level, difficulty, minimum card level, win, stars, dead-card flag, autoplay-related fields, foil-card count, effects and dead-enemy results. `CampaignFinishBattleResult` has card progress and rewards. This shows the request/result schema; it does not show who computes stars, how results are validated, or whether rewards are always granted.
2. `CampaignFinishBattleRequestHandler` declares `HandleRequest`, `WinCampaignBattle`, `AddExpToCardsForBattle`, and `TriggerMission` with loot, time, RNG and mission-related arguments. Its exported bodies return defaults. This supports following the call chain, but does not prove a particular ordering, XP formula, mission rule or network boundary.
3. Level-up and ability-upgrade request structures separately carry target card, sacrifice-card IDs and sacrifice resources. Evolution request additionally has structured resource/rarity/amount tuples; ascension identifies a target card. These shapes do not prove permissible material values or atomicity.
4. Equipment equip/unequip requests carry equipment IDs, a card ID, flags, and an event source. The handler has card/deck lookup declarations; empty bodies do not establish ownership checks, auto-unequip or failure policy.
5. Dungeon completion and tower completion carry mode-specific information, result flag and applied-effect/dead-enemy lists. This supports mode-specific outcome records while leaving reward generation and enforcement unresolved.
6. `DataModelEquipment` declares set ID, slot, rarity, rank, level, attribute config/types and unique ID, with JSON and Protobuf annotations. `DataModelProgressCampaign` declares status, starts, wins and stars with difficulty-parameterized methods. `DataRootModelResources` declares a resource-type dictionary. The serialization keys are reference schema details, not a requirement to clone its format. Default-return accessors are not evidence of data values.
7. `DataFeaturePossibleLoot` declares a cache keyed by string and a `ClearCache` method. That does not reveal cache lifetime, correctness, guaranteed rewards or probability calculations.

## Individual declaration ledger

Paths relative to `unity-scripts/`. Direct fields and top-level methods only; properties and constructors may be omitted.

| Path | Type | Detected direct fields | Detected method names |
| --- | --- | --- | --- |
| `BlackDeck.Data/BlackDeck/Data/CampaignFinishBattleRequestHandler.cs` | `CampaignFinishBattleRequestHandler : DataHandlerBase<CampaignFinishBattleRequest, CampaignFinishBattleResult>` | — | `HandleRequest`, `WinCampaignBattle`, `AddExpToCardsForBattle`, `TriggerMission` |
| `BlackDeck.Data/BlackDeck/Data/CardLevelUpRequestHandler.cs` | `CardLevelUpRequestHandler : DataHandlerBase<CardLevelUpRequest, CardLevelUpResult>` | — | `HandleRequest` |
| `BlackDeck.Data/BlackDeck/Data/CardEvolveRequestHandler.cs` | `CardEvolveRequestHandler : DataHandlerBase<CardEvolveRequest, CardEvolveResult>` | — | `HandleRequest` |
| `BlackDeck.Data/BlackDeck/Data/EquipOrUnEquipEquipmentRequestHandler.cs` | `EquipOrUnEquipEquipmentRequestHandler : DataHandlerBase<EquipOrUnEquipEquipmentRequest, EquipOrUnEquipEquipmentRequestResult>` | — | `HandleRequest`, `GetCards`, `GetDeckByCardId` |
| `BlackDeck.Data/BlackDeck/Data/DataModelEquipment.cs` | `DataModelEquipment : DataModelBase, IDataModelEquipment` | `SetId`, `Slot`, `Rarity`, `Rank`, `Level`, `IsOld`, `IdAttributeConfig`, `AttributeTypes`, `Id`, `_equipmentElementConfig`, `_setConfig`, `_attributes`, `_multiSelectAttributes`, `_randomSecondaryAttributes` | `SetupId`, `GetScore`, `FindConfig`, `Equals`, `IsSame`, `IsAttackTypes`, `IsFractionType`, `IsValid`, `ToString` |
| `BlackDeck.Data/BlackDeck/Data/DataModelProgressCampaign.cs` | `DataModelProgressCampaign : DataModelBase, IDataModelProgressCampaign` | — | `AddStart`, `SetCompleted`, `AddWins`, `GetWins`, `GetStars`, `SetStars` |
| `BlackDeck.Data/BlackDeck/Data/DataRootModelResources.cs` | `DataRootModelResources : DataRootModelBase` | `Resources` | — |
| `BlackDeck.Data/BlackDeck/Data/DataFeaturePossibleLoot.cs` | `DataFeaturePossibleLoot : DataFeatureBase` | `CachedLoot` | `ClearCache` |
| `BlackDeck/BlackDeck/CampaignFinishBattleRequest.cs` | `CampaignFinishBattleRequest : BaseRequest<CampaignFinishBattleRequest, CampaignFinishBattleResult>` | `Difficulty`, `Level`, `Chapter`, `MinimumCardLevel`, `HaveDeadCards`, `AutoBattle`, `InstantBattlesCounter`, `AutoSellEquipmentsRanks`, `IsWin`, `Stars`, `FoilCards`, `CardsAppliedEffects`, `DeadEnemyCardsResult`, `TutorialStageId` | — |
| `BlackDeck/BlackDeck/CampaignFinishBattleResult.cs` | `CampaignFinishBattleResult : BaseResult` | `CardProgresses`, `Rewards` | — |
| `BlackDeck/BlackDeck/CardLevelUpRequest.cs` | `CardLevelUpRequest : BaseRequest<CardLevelUpRequest, CardLevelUpResult>` | `TargetCard`, `SacrificeCardIds`, `SacrificeResources` | — |
| `BlackDeck/BlackDeck/CardEvolveRequest.cs` | `CardEvolveRequest : BaseRequest<CardEvolveRequest, CardEvolveResult>` | `TargetCard`, `SacrificeCardIds` | — |
| `BlackDeck/BlackDeck/CardAscensionRequest.cs` | `CardAscensionRequest : BaseRequest<CardAscensionRequest, CardAscensionResult>` | `TargetCardId` | — |
| `BlackDeck/BlackDeck/CardAbilityUpgradeRequest.cs` | `CardAbilityUpgradeRequest : BaseRequest<CardAbilityUpgradeRequest, CardAbilityUpgradeResult>` | `TargetCard`, `SacrificeCardIds`, `SacrificeResources` | — |
| `BlackDeck/BlackDeck/DungeonsFinishBattleRequest.cs` | `DungeonsFinishBattleRequest : BaseRequest<DungeonsFinishBattleRequest, DungeonsFinishBattleResult>` | `AutoBattle`, `AutoGrinding`, `DungeonID`, `DungeonLevel`, `IsWin`, `HaveDeadCards`, `FoilCards`, `InstantBattlesCounter`, `AutoSellEquipmentsRanks`, `CardsAppliedEffects`, `DeadEnemyCardsResult`, `TargetDeckCards` | — |
| `BlackDeck/BlackDeck/TowerFinishBattleRequest.cs` | `TowerFinishBattleRequest : BaseRequest<TowerFinishBattleRequest, TowerFinishBattleResult>` | `Progress`, `Checkpoint`, `MaxProgress`, `MaxFloor`, `LastProgress`, `FoilCards`, `IsWin`, `CardsAppliedEffects`, `DeadEnemyCardsResult` | — |
| `BlackDeck/BlackDeck/EquipOrUnEquipEquipmentRequest.cs` | `EquipOrUnEquipEquipmentRequest : BaseRequest<EquipOrUnEquipEquipmentRequest, EquipOrUnEquipEquipmentRequestResult>` | `EquipEquipmentIds`, `UnEquipEquipmentIds`, `CardId`, `IsDestroy`, `IsAll`, `Source` | — |

## Implementation implications for our original game

- Keep the simulation result distinct from reward preview and the committed persistent transaction; use stable identifiers rather than display names.
- Specify validation and idempotency for completion, upgrades, gear transfers and material consumption before implementing them. Protect progress on interruptions or save failure; do not claim reference atomicity without evidence.
- Record battle context and reward attribution only as needed for reproducible behavior. Make the local single-player PC version complete before designing any optional network authority.
- Investigate request/result definitions, all matching handlers and models, `IDataRequestContext`, time/random providers, and actual bodies in other exports; track unknowns separately from our project choices.

## Selected lower-level samples

In `source-code/cpp2il_isil/IsilDump/BlackDeck.Data/BlackDeck/Data/`, the `DataModelProgressCampaign.AddStart` export shows a load, increment by one and store to object offset 20. The high-level class has a `Starts` property, but the snippet alone does not prove field layout or when the method is called; treat the link as a hypothesis pending layout and call-site verification. `AddWins`, `SetStars` and `GetStars` include unsupported lifted instructions, so their index and update policies remain unresolved.

Sampled `DataFeatureCardEvolve` eligibility/sacrifice methods also contain unsupported instructions. `DataFeatureCardsStats.BaseStrength` spans over 1,300 lifted lines with 186 `NotImplemented` markers; `CampaignFinishBattleRequestHandler.HandleRequest` has over 1,300 lifted lines with 95 such markers. These counts describe this particular export, not the complexity of the original source. They make reconstruction from this output alone unreliable; no formulas or ordering are adopted from them.
