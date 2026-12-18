# Twenty questions we need answered about the reference

Reference: `black_deck_re` commit `16d344fad82b741779e8fe5505907d87e524aaca`. This document records the result of checking the listed files, not a claim of full source recovery or a report of playing the game. **Answer** states what the exports support; **remaining question** states what they do not. Interface declarations show intended data/API shape, not verified runtime behavior. Many implementation bodies are decompiler stubs and parts of the ISIL export have unsupported instructions. The user's generated visual concepts are not verified reference-game screenshots.

Unless otherwise specified, `BlackDeck/…` below means `unity-scripts/BlackDeck/BlackDeck/…`; other paths are relative to the reference root. Use the suggested next evidence before turning uncertain observations into rules.

## Combat

### 1. How many cards occupy the battle board, and where?

**Answer:** The `models/BattleWindow.glb` export has two position groups with six named children each, including a leader-labeled child. The separate Gods battle model labels an altar position. This confirms exported nodes, not active occupancy. These position nodes lack explicit transforms in the GLB JSON; original Unity layout is not recovered.

**Remaining question:** actual simultaneous cards, shape, initial formation, protection and placement priority. **Next:** find serialized `RectTransformArray` references, original UI layout or verified gameplay. Do not treat six node names as six guaranteed active units.

**Sources:** `models/BattleWindow.glb`, `models/GodsBattleWindow.glb`, `unity-scripts/BlackDeck.UI/BlackDeck/UI/BattleWindowFields.cs`, `unity-scripts/BlackDeck.Battle/BlackDeck/Battle/BattleLogicsFields.cs`.

### 2. Can the player choose attackers and targets?

**Answer:** `BattleCardUI` declares `OnTap`/`OnPress`; `FeatureBattleCard` declares card/UI lookup, tap/press handlers, available-move and active-card helpers. Combat exposes `StartMove(attacker, target)`. This supports a card-interaction system and target-aware action API.

**Remaining question:** whether a tap attacks, selects, opens info or varies by state; actual legal-target rules and manual versus AI control. **Next:** trace inherited button events and usable call sites; selected ISIL has many unsupported instructions.

**Sources:** `unity-scripts/BlackDeck.UI/BlackDeck/UI/BattleCardUI.cs`, `unity-scripts/BlackDeck.Feature/BlackDeck/Features/FeatureBattleCard.cs`, `BlackDeck/IBattleLogics.cs`.

### 3. How are turns scheduled?

**Answer:** The controller declares team-turn ordering, multiple turn counters, a turn-start event and `StartBattle(bool randomTeamFirst = false)`. The AI interface exposes move calculation. These establish state and entry points, not an actual schedule.

**Remaining question:** who acts first in each mode, whether every ready card acts, action selection and timing. **Next:** reconstruct `NextTurn`/`TransferTurn` and compare a recorded battle; default parameter names alone do not prove what callers pass.

**Sources:** `BlackDeck/IBattleLogics.cs`, `unity-scripts/BlackDeck.Battle/BlackDeck/Battle/BattleLogics.cs`, `BattleLogicsAI.cs` in that same directory.

### 4. What is the damage and retaliation formula?

**Answer:** The card-state interface exposes maximum/current/modified Strength, received/caused damage, shield and effect state. Damage-info and utility declarations name critical, block, parry, evasion and retaliation-related concepts. No working formula was recovered.

**Remaining question:** order, caps, critical/evasion odds, when values are snapshotted and retaliation eligibility. **Next:** obtain reliable implementation/config and test outcomes; the project's current melee formula is an independent project choice.

**Sources:** `BlackDeck/IBattleCardState.cs`, `BlackDeck/IBattleCardDamageInfo.cs`, `BlackDeck/IBattleLogicsUtils.cs`.

### 5. How do statuses expire and triggers interact?

**Answer:** `IBattleCardEffect` exposes source/owner/target, trigger context, duration, pause, death-removal and completion queries. Trigger APIs name spawn, damage, parry, shield break, transformation, death and chain damage.

**Remaining question:** precise order, stacking/refresh, tick boundaries, loop prevention and effects after source death. **Next:** trace effect update/trigger call sites and verified configs. Names such as fire/frost do not establish their effect values.

**Sources:** `BlackDeck/IBattleCardEffect.cs`, `BlackDeck/IBattleLogicsTrigger.cs`, `BlackDeck/IConfigAbilityBase.cs`.

## Cards and equipment

### 6. Are rarity and rank the same thing?

**Answer:** No at the **type/schema level**: `ConfigEnums.cs` declares separate `RarityType` and `RankType` enums, and `IDataModelCard` separately exposes rank, level, XP and ascension. The pinned rarity enum names Common through Legendary; rank enum names Rank1–Rank6.

**Remaining question:** starting rank for each rarity, visual star mapping and whether rarity can change. **Next:** locate real card configurations and rank-up behavior. Separate enum types do not themselves prove all combinations are usable.

**Sources:** `unity-scripts/BlackDeck.Core/BlackDeck/ConfigEnums.cs`, `BlackDeck/IDataModelCard.cs`, `BlackDeck/IConfigCard.cs`.

### 7. How is the maximum card level calculated?

**Answer:** `IConfigCardUpgrade.GetCardMaxLevel` accepts rank, rarity and a Town Hall cap configuration; the card-level-cap interface declares current and next cap. A separate XP lookup sample resembles a bounded table lookup, but the actual data table and complete cap formula are not recovered.

**Remaining question:** whether the project's proposed `10 × stars` target applies, how account bonuses work and how excess XP is treated. **Next:** inspect verified serialized tables and usable handler code.

**Sources:** `BlackDeck/IConfigCardUpgrade.cs`, `BlackDeck/IFeatureCardLevelCap.cs`, `source-code/cpp2il_isil/IsilDump/BlackDeck.Config/BlackDeck/Config/CardUpgradeConfig.txt`.

### 8. How are card abilities organized and upgraded?

**Answer:** Card config declares attack, two passive and leader ability lists. Ability bundles contain level, ascension and ability definitions; a deck card exposes ability lookup and per-slot level. Ability-upgrade APIs expose price, materials and available slots.

**Remaining question:** which cards get which slots, unlock thresholds, upgrade costs and replacement/stacking rules. **Next:** trace actual card configuration and skill-upgrade handler, not empty getter bodies.

**Sources:** `BlackDeck/IConfigCard.cs`, `BlackDeck/IAbilitiesObjects.cs`, `BlackDeck/IDeckCard.cs`, `BlackDeck/IFeatureCardAbilityUpgrade.cs`.

### 9. What does evolution consume and preserve?

**Answer:** The evolve interface declares readiness, sacrifice count, eligible cards and price queries; the request carries a target, sacrifice card IDs and resource/rarity/amount tuples.

**Remaining question:** exact input requirements, whether level resets, what happens to XP, skills, ascension and gear, and atomicity. **Next:** reconstruct handler with supported tools and locate its config. Current exported handler/ISIL is insufficient to validate the proposed project rule.

**Sources:** `BlackDeck/IFeatureCardEvolve.cs`, `BlackDeck/CardEvolveRequest.cs`, `unity-scripts/BlackDeck.Data/BlackDeck/Data/CardEvolveRequestHandler.cs`.

### 10. What equipment slots and locks exist?

**Answer:** The current snapshot's `EquipmentSlot` enum names Sword, Helmet, Shield, Gloves, Chest, Foot, Ring, Necklace, Banner and Foil plus sentinels. The equipment config exposes max slots and slot-lock queries, and a lock record contains slot, lock type and value.

**Remaining question:** which are normal equip slots, which are available together, and when each unlocks. **Next:** examine actual lock configs and caller behavior; enum membership does not prove the project's 6+3 unlock schedule.

**Sources:** `BlackDeck/EquipmentSlot.cs`, `BlackDeck/IConfigEquipment.cs`, `BlackDeck/IConfigEquipmentLockSlot.cs`.

### 11. How do equipment set bonuses work?

**Answer:** Set configuration declares `CountToBonus`, effects, abilities and equipment elements. Equipment collection exposes queries for a card's sets and non-stacking tags. This shows a threshold-related representation and queries, not the activation algorithm.

**Remaining question:** actual thresholds, allowed pieces, stacking, faction restrictions and calculation order. **Next:** inspect set data plus stat calculation and ensure previews agree with battle stats.

**Sources:** `BlackDeck/IConfigSetEquipment.cs`, `BlackDeck/IFeatureEquipmentCollection.cs`, `unity-scripts/BlackDeck.Data/BlackDeck/Data/DeckCard.cs`.

### 12. What are the summon odds and guarantee rules?

**Answer:** Summon interfaces expose possible cards and raw/multiplied rate queries; config has weights, a first-cycle-named multiplier and a guaranteed-rarity query. No rates or guarantee schedule were found in the checked declarations.

**Remaining question:** actual pools, probability normalization, pity/guarantee conditions and the meaning of a cycle. **Next:** verify actual game-config tables and handlers. A guarantee-related method name alone is not evidence of a universal pity system.

**Sources:** `BlackDeck/IFeatureSummon.cs`, `unity-scripts/BlackDeck.Config/BlackDeck/Config/SummonConfig.cs`, `DataSummonItem.cs` in the same directory.

### 13. Can a card be obtained with fragments?

**Answer:** A fragment-summon interface exposes card-to-shard lookup, count, price, card limit and a summon operation; configuration names card IDs, prices and limits. This is evidence of a fragment-related API/data model.

**Remaining question:** exact requirements, substitute shards, repeat limits and overflow. **Next:** inspect real configs and transaction handler before designing our economy.

**Sources:** `BlackDeck/IFeatureFragmentSummon.cs`, `BlackDeck/FragmentSummonRequest.cs`, `unity-scripts/BlackDeck.Config/BlackDeck/Config/FragmentSummonCardConfig.cs`.

## Modes, rewards and presentation

### 14. How are campaign stars calculated?

**Answer:** The campaign feature has `StarsByCards(aliveCards, stageData)` and `CountAliveCards(cards)`; stage config names two- and three-star card thresholds. This indicates survivor count is an input to a star-related API, not its exact formula.

**Remaining question:** which cards count, comparison operators, actual thresholds and when rewards apply. **Next:** inspect a trustworthy implementation or observed battles; sampled ISIL contains unsupported instructions.

**Sources:** `BlackDeck/IFeatureCampaign.cs`, `BlackDeck/IConfigCampaignStage.cs`, `source-code/cpp2il_isil/IsilDump/BlackDeck.Feature/BlackDeck/Features/FeatureCampaign.txt`.

### 15. Do dungeons use the same deck and stage restrictions as campaign?

**Answer:** Dungeon APIs expose chapter/faction variants, whether a dungeon uses the player's own deck, dungeon-deck IDs and an energy-related UI path. Dungeon-chapter config adds card tags and an energy type.

**Remaining question:** exact eligible factions/cards, decks, energy costs, schedules and reward rules. **Next:** inspect dungeon configs and start/finish handlers; names do not establish concrete restrictions.

**Sources:** `BlackDeck/IFeatureDungeons.cs`, `BlackDeck/IConfigDungeonChapter.cs`, `unity-scripts/BlackDeck.Data/BlackDeck/Data/DungeonsStartBattleRequestHandler.cs`.

### 16. What is tracked in Tower?

**Answer:** Tower interfaces expose floor/progress conversions, checkpoints, generated card IDs, kill progress and reward queries; checkpoint config has floor ranges and reward/monolith-named fields.

**Remaining question:** floor count, persistence, specific buffs/traps, reset cadence and reward amounts. **Next:** reconstruct tower configs and handlers; the names do not prove the project's planned daily reset.

**Sources:** `BlackDeck/IFeatureTower.cs`, `unity-scripts/BlackDeck.Config/BlackDeck/Config/EventTowerCheckPoint.cs`.

### 17. Is Arena live player-versus-player, and how is it scored?

**Answer:** Arena exposes opponent selection, defense logs, league rewards, a score query and battle-complete operation. PVP config declares matchmaking/rating and fake-deck-related fields.

**Remaining question:** whether fights are real-time or asynchronous, actual matchmaking, score formula, bots and rewards. **Next:** examine network requests, opponent data and gameplay; avoid claiming live play from the API.

**Sources:** `BlackDeck/IFeatureArena.cs`, `unity-scripts/BlackDeck.Config/BlackDeck/Config/PVPConfig.cs`.

### 18. How does Guild Boss progress work?

**Answer:** The guild-boss interface exposes boss/difficulty state, total/user damage queries, energy checks, attack-state checks, damage submission, ranking and chest claims. These are distinct operations.

**Remaining question:** damage formula, player/deck reuse rules, boss health, time window and chest thresholds. **Next:** trace start/finish handlers and real config; do not infer a daily schedule or shared-health semantics from method names alone.

**Sources:** `BlackDeck/IFeatureGuildBoss.cs`, `unity-scripts/BlackDeck.Data/BlackDeck/Data/DataHandlerGuildBossStartBattle.cs`, `DataHandlerGuildBossFinishBattle.cs` in the same directory (handlers identified, not fully reviewed).

### 19. How are rewards generated and granted?

**Answer:** Reward APIs expose daily/activity claims, reward merging/sorting and `GenerateLoot`; item-group config exposes group type, weights and an RNG parameter. Campaign completion request/result schemas contain battle details, rewards and card-progress fields.

**Remaining question:** actual drop distributions, guarantee/limit semantics, server versus local authority, overflow and retry/idempotency. **Next:** trace request handlers and verified loot tables. A possible-loot listing is not a guaranteed drop.

**Sources:** `BlackDeck/IFeatureRewards.cs`, `BlackDeck/IGameItemGroup.cs`, `BlackDeck/CampaignFinishBattleRequest.cs`, `BlackDeck/CampaignFinishBattleResult.cs`.

### 20. How are battle animations synchronized with gameplay?

**Answer:** Battle-animation APIs declare melee/ranged/projectile effects and separate callbacks named hit and full completion; battle UI fields distinguish default/overhead effect and arrow transforms. Auto-battle exposes a UI-related parameter.

**Remaining question:** when damage is committed relative to the callbacks, actual durations, pause/fast behavior and whether UI-less battles are mechanically identical. **Next:** trace supported runtime code or observe the real game. Our design can deliberately make state resolution independent of visual playback, but that is not a proven reference rule.

**Sources:** `BlackDeck/IBattleWindowAnimation.cs`, `BlackDeck/IFeatureAutoBattle.cs`, `unity-scripts/BlackDeck.UI/BlackDeck/UI/BattleWindowFields.cs`.

## Priority plan

1. Recover board topology, selection, turn order, attack resolution and death/replacement first: they underpin all modes.
2. Find trustworthy card/upgrade/equipment configuration and transaction behavior before choosing numbers.
3. Establish one original deterministic simulation and safe save/transaction model; then add campaign and mode-specific rules.
4. Design the PC UI with bottom navigation, readable VFX and no unit/hero portraits for the current pass; implement an adaptive phone layout separately.
5. Continue checking assets, animation and audio in parallel, using original assets. Do not equate an inventory with a complete visual or sound study.
