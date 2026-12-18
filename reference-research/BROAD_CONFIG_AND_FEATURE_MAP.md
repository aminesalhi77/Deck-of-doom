# Broad configuration and gameplay-interface declaration map

Reference commit `16d344fad82b741779e8fe5505907d87e524aaca`. This is a **wide, mechanically extracted declaration pass**, not a semantic audit. It maps 243 previously metadata-only configuration files, including any generated files, and 66 gameplay/configuration interfaces. Only the selected interfaces discussed in the narrative below were individually interpreted in this pass; other extracted declarations need close review. A machine-generated ledger may omit multiline, nested or unusual declarations. Refer to the source path before relying on a row.

`unity-scripts/BlackDeck.Config/` has 364 first-party indexed C# files: 121 received earlier signature/stub reviews, while these remaining 243 receive declaration indexing, **not completed source review**. Runtime algorithms, actual serialized values, nested/generated code and third-party libraries are not established by this inventory.

## Config loading and starting data — focused observations

- `LocalJsonConfigParser` declares `ReadAll(IEnumerable<string> files)`, `ReadJson(string json)`, and `ReplaceRefs(JToken token)`. Exported bodies return defaults; names do not prove which files were shipped or when references resolve.
- `ModuleConfig` exposes references for card, ability, loot, deck, campaign, dungeon, arena, equipment and other configuration domains, and declares asynchronous initialization from an entity dictionary. Its nested async state-machine body is not reconstructed. `IFeatureConfigBundleLoader` separately exposes addressable bundle URL/path, cache state and asynchronous loading. This supports investigating bundled or remote configuration; it does not prove particular data is missing, downloaded, current or authoritative.
- `DataConfig` declares default card IDs, default decks, resources, initial level and rank data; no actual starting values are recoverable from these C# stubs. Treat any concrete new-game inventory as a project decision until supported by data.

## Progression, collection and equipment — focused interface observations

- `IFeatureCardLevelUp`: asynchronous level-up accepts a target card and sacrifice list; separate queries expose eligible sacrifices, XP, price and level progress. This shows an interface separation between preview/check and execution, not validation order, transaction guarantees or XP formula.
- `IFeatureCardEvolve`: declares readiness, sacrifice count and price queries plus an async evolve operation. `IFeatureCardAscension` declares resource prices and a soul-mixing interface. `IFeatureCardAbilityUpgrade` declares per-slot upgrade availability, sacrifice count and price queries. None proves exact eligibility or costs.
- `IFeatureCardCollection` distinguishes unit and hero pools/capacities and exposes card creation, lookups, favorite state, deck membership and preview-like methods for evolved/ascended/equipped variants. Signatures do not prove whether those previews mutate data; implementation is not reviewed.
- `IFeatureDecks` exposes deck capacity, mode-specific decks, leader/card lookups, change/copy and batched equip/unequip. The value of the capacity and card assignment rules remain unknown. `IConfigEquipmentTable` exposes buy, sell, upgrade price and random-weight queries but no formula.

## Modes and rewards — focused interface observations

- `IFeatureCampaign.StarsByCards(int aliveCards, IConfigCampaignStage stageData)` links a star calculation API to a count of alive cards and a stage config; `CountAliveCards` is also declared. This supports alive-card involvement at the interface level, but not which cards qualify, the formula, thresholds, or whether all modes use it.
- `IFeaturePossibleLoot` distinguishes limited and unlimited possible-loot queries for campaign and dungeons, and filters by game item type/resource. These are possible-loot interfaces, not guaranteed rewards or confirmed actual drops. `IDataLootConfig` exposes a mode, limit and three generic parameters; their interpretation is not established. `IGameItemGroup` exposes a group type, weighted items and an RNG-accepting method but not its distribution.
- `IFeatureDungeons` distinguishes faction-related dungeons, dungeon-specific decks and dungeon chapter queries. It does not prove exact schedules, costs or unlock requirements.
- `IFeatureTower` exposes floor/progress conversion, checkpoint and kill state, generated decks, battle-completion request creation and reward queries. `EventTowerCheckPoint` declares floor bounds, caged-unit level, named monolith values and several reward lists; effect frequency and values remain unknown.
- `IFeatureArena` exposes player/enemy lists, rating score query, defense logs, asynchronous battle completion and league reward claims. `PVPConfig` contains rating/matchmaking, fake-deck and league-loot fields. None establishes live PvP, matchmaking algorithm, scoring formula or economy.

## Machine-extracted configuration declarations

Each row lists directly detected type, field and method names, not semantics or values. This is deliberately a navigation aid for future manual review; generated assembly metadata has no gameplay significance. Paths are relative to `unity-scripts/`.

| Source path | First detected type | Detected direct field names | Detected method names |
| --- | --- | --- | --- |
| `BlackDeck.Config/BlackDeck/Config/AIConfig.cs` | `AIConfig : BaseConfig, IConfigAI` | `botCampaign`, `playerCampaign`, `dungeons`, `botTower`, `playerTower`, `botPVP`, `playerPVP`, `botGuildBoss`, `playerGuildBoss`, `botGuildWar`, `playerGuildWar` | `GetDataAI`, `CreateDataAI` |
| `BlackDeck.Config/BlackDeck/Config/AIDungeonConfig.cs` | `AIDungeonConfig` | `id`, `bot`, `player` | — |
| `BlackDeck.Config/BlackDeck/Config/ActivityRewardConfig.cs` | `ActivityRewardConfig : IActivityRewardConfig` | `minutes`, `loot` | — |
| `BlackDeck.Config/BlackDeck/Config/ActivityRewardsConfig.cs` | `ActivityRewardsConfig : BaseConfig, IConfigActivityRewards, IAutoConfigurable` | `rewards` | `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/AdConfig.cs` | `AdConfig : BaseConfig, IAdConfig` | `afterBattleButtonsDelayMilliseconds`, `redealHideAutoplayDelayMilliseconds`, `adResurrectAutoplayDelayMilliseconds`, `adResurrectMaxCardPowerRatio` | — |
| `BlackDeck.Config/BlackDeck/Config/AntiCheatConfig.cs` | `AntiCheatConfig : BaseConfig, IAntiCheatConfig, IAutoConfigurable, IConfigServer` | `groups` | `UpdateConfig`, `GetServerJson` |
| `BlackDeck.Config/BlackDeck/Config/AntiCheatGroupConfig.cs` | `AntiCheatGroupConfig` | `group`, `activeDayMult`, `activityTimeMult`, `ltvUsdMult`, `adMult`, `multiplierMistrust`, `multiplierCheater`, `addValue` | — |
| `BlackDeck.Config/BlackDeck/Config/AntiCheatIntervalConfig.cs` | `AntiCheatIntervalConfig : BaseConfig, IAntiCheatIntervalConfig, IAutoConfigurable` | `items` | `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ArenaPresetConfig.cs` | `ArenaPresetConfig : BaseConfig, IArenaPresetConfig` | `presetBattlesCount`, `presetDecksJson` | — |
| `BlackDeck.Config/BlackDeck/Config/AssetBundlesConfigLegacy.cs` | `AssetBundlesConfigLegacy : IAssetBundles` | `versionConfigs`, `androidBundles`, `iosBundles`, `actualVersions`, `links` | `GetBundlesByID` |
| `BlackDeck.Config/BlackDeck/Config/AssetLocalLink.cs` | `AssetLocalLink` | `remoteAsset`, `localAsset` | — |
| `BlackDeck.Config/BlackDeck/Config/AvatarGroup.cs` | `AvatarGroup : IAvatarGroup` | `groupType`, `groupName`, `avatarConfigs` | — |
| `BlackDeck.Config/BlackDeck/Config/BaseConfig.cs` | `BaseConfig : ScriptableObject` | — | — |
| `BlackDeck.Config/BlackDeck/Config/CodeContainerJint.cs` | `CodeContainerJint : BaseConfig, ICodeContainerJint` | `code` | — |
| `BlackDeck.Config/BlackDeck/Config/ColorConverter.cs` | `ColorConverter : JsonConverter` | — | `WriteJson`, `ReadJson`, `CanConvert` |
| `BlackDeck.Config/BlackDeck/Config/ConditionTutorialCard.cs` | `ConditionTutorialCard : IConditionTutorialCard` | `id`, `notMaxLvl`, `notMaxAttackAbility` | — |
| `BlackDeck.Config/BlackDeck/Config/ConditionTutorialCards.cs` | `ConditionTutorialCards : IConditionTutorialCards` | `rarityAny`, `ascendAll`, `heroCount` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigAdInterstitial.cs` | `ConfigAdInterstitial : BaseConfig, IConfigAdInterstitial, IAutoConfigurable` | `places`, `_placesCache` | `GetPlace`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigAdInterstitialPlace.cs` | `ConfigAdInterstitialPlace : IConfigAdInterstitialPlace` | `placeId`, `isActive` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigAdRewards.cs` | `ConfigAdRewards : BaseConfig, IConfigAdRewards, IAutoConfigurable` | `places`, `battleRewardCategories`, `battleRewardLoots`, `_placesCache`, `_battleRewardCategoriesCache`, `_battleRewardLootsCache` | `GetPlace`, `HasPlace`, `GetCategory`, `GetBattleRewardLoots`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigAdRewardsBattleRewardCategory.cs` | `ConfigAdRewardsBattleRewardCategory : IConfigAdRewardsBattleRewardCategory` | `category`, `maxDailyRewards`, `maxConsecutiveRewards`, `cooldown`, `skipCooldown` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigAdRewardsBattleRewardLoot.cs` | `ConfigAdRewardsBattleRewardLoot : IConfigAdRewardsBattleRewardLoot` | `placeId`, `category`, `tag`, `loot` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigAdRewardsPlace.cs` | `ConfigAdRewardsPlace : IConfigAdRewardsPlace` | `placeId`, `isActive`, `videoCount`, `rewardParam`, `extraParam` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigAltarsUpgrade.cs` | `ConfigAltarsUpgrade : ConfigGodsUpgrade` | — | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigArenaLeague.cs` | `ConfigArenaLeague : IConfigArenaLeague` | `league`, `cups`, `playerSpeed`, `playerShift`, `playerCurveMultiplier`, `minRatingChange`, `winMult`, `deckBonus`, `enemiesCount`, `minRatingIncrementHard`, `maxRatingIncrementHard`, `minDPIncrementHard`, `maxDPIncrementHard`, `ratingStepHard`, `dpStepHard`, `minRatingIncrementMedium`, `maxRatingIncrementMedium`, `minDPMedium`, `maxDPMedium`, `ratingStepMedium`, `dpStepMedium`, `minRatingDecrementEasy`, `maxRatingDecrementEasy`, `minDPEasy`, `maxDPEasy`, `ratingStepEasy`, `dpStepEasy`, `rankSearchStep`, `lootPackageRanking`, `lootPackageTop100`, `missionPrefix`, `rewardWin` | `UpdateFrom` |
| `BlackDeck.Config/BlackDeck/Config/ConfigArenaLeagueDp.cs` | `ConfigArenaLeagueDp : IConfigArenaLeagueDp` | `league`, `deckPower`, `cups`, `dailyLossesCount` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigAvatars.cs` | `ConfigAvatars : BaseConfig, IConfigAvatars` | `avatarGroups` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigBattlePuzzle.cs` | `ConfigBattlePuzzle : IConfigBattlePuzzle` | `_starAmount`, `_configMiniGame` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigBeta.cs` | `ConfigBeta : BaseConfig, IConfigBeta, IConfigServer, IAutoConfigurable` | `isBetaAvailable`, `betaAvailableVersion`, `deviceIds` | `GetServerJson`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigCardMiniGame.cs` | `ConfigCardMiniGame : IConfigCardMiniGame` | `_cardImage`, `_cardPower`, `_loots` | `AddRangeLoot` |
| `BlackDeck.Config/BlackDeck/Config/ConfigCardSkin.cs` | `ConfigCardSkin : BaseConfig, IConfigCardSkin` | `skinId`, `cardId`, `spriteId`, `avatarId`, `unlockTime`, `rarityType`, `statLevels` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCardSkinStatLevel.cs` | `ConfigCardSkinStatLevel : BaseConfig, IConfigCardSkinStatLevel` | `level`, `primaryStatType`, `primaryStatValue`, `bonusStatType`, `bonusStatValue` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCardSkinUpgradeLevel.cs` | `ConfigCardSkinUpgradeLevel : BaseConfig, IConfigCardSkinUpgradeLevel` | `level`, `price`, `resourceType` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCardSkins.cs` | `ConfigCardSkins : BaseConfig, IConfigCardSkins` | `skins`, `rareUpgradeLevels`, `epicUpgradeLevels`, `legendaryUpgradeLevels`, `rareSkinColorHex`, `epicSkinColorHex`, `legendarySkinColorHex`, `resetResourceType`, `resetResourcePrice`, `resourceConversionRate`, `isCardSkinsLocked`, `avatarSkinUnlockLevel` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCompensation.cs` | `ConfigCompensation : IConfigCompensation` | `letterId`, `startDate`, `endDate`, `globalCompensation`, `cardCompensations`, `setBonusCompensations`, `artifactCompensations` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCompensationArtifact.cs` | `ConfigCompensationArtifact : ConfigCompensationBase, IConfigCompensationArtifact, IConfigCompensationBase` | `setId`, `countForCompensation`, `isEquipped` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCompensationBase.cs` | `ConfigCompensationBase : IConfigCompensationBase` | `loot`, `ltv` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCompensationCard.cs` | `ConfigCompensationCard : ConfigCompensationBase, IConfigCompensationCard, IConfigCompensationBase` | `cardId`, `skillCompensations` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCompensationCardSkill.cs` | `ConfigCompensationCardSkill : ConfigCompensationBase, IConfigCompensationCardSkill, IConfigCompensationBase` | `skillSlot`, `resetSkill` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCompensationGlobal.cs` | `ConfigCompensationGlobal : ConfigCompensationBase, IConfigCompensationGlobal, IConfigCompensationBase` | `minRank` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCompensationSetBonus.cs` | `ConfigCompensationSetBonus : ConfigCompensationBase, IConfigCompensationSetBonus, IConfigCompensationBase` | `setId` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigCompensations.cs` | `ConfigCompensations : BaseConfig, IConfigCompensations` | `compensations` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigContractResolver.cs` | `ConfigContractResolver : DefaultContractResolver` | `_techFields` | `CreateProperties` |
| `BlackDeck.Config/BlackDeck/Config/ConfigConverterUtils.cs` | `ConfigConverterUtils` | — | `GetSerializeFilds` |
| `BlackDeck.Config/BlackDeck/Config/ConfigEnemyGods.cs` | `ConfigEnemyGods : BaseConfig, IConfigEnemyGods` | `enemyCards` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigFoil.cs` | `ConfigFoil : BaseConfig, IConfigFoil, IAutoConfigurable` | `essenceResourceType`, `essenceShopPackCategory`, `configFoilLevels`, `_foilLevelConfigsCache` | `GetFoilLevelConfigByLevel`, `IsMaxFoilLevel`, `CalculateReturnEssenceAmount`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGods.cs` | `ConfigGods : BaseConfig, IConfigGods` | `enemyGods`, `fragments`, `outAbility`, `isTestFight`, `isPreviewInfoButton` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGodsSummon.cs` | `ConfigGodsSummon : BaseConfig, IConfigGodsSummon, IAutoConfigurable` | `main`, `dropTypes`, `existItems`, `notExistItems` | `GetRandomItem`, `GetRandomAmountFromItem`, `GetWeightsRate`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGodsSummonDropType.cs` | `ConfigGodsSummonDropType : IConfigGodsSummonDropType` | `type`, `topX`, `dropWeight`, `weights` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGodsSummonItem.cs` | `ConfigGodsSummonItem : IConfigGodsSummonItem` | `id`, `dropWeight`, `weights` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGodsSummonMain.cs` | `ConfigGodsSummonMain : IConfigGodsSummonMain, ISerializationCallbackReceiver` | `topDropFactor`, `overheadExp`, `gemPrice1`, `gemPrice10`, `_obscuredGemPrice1`, `_obscuredGemPrice10` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGodsSummonWeight.cs` | `ConfigGodsSummonWeight : IConfigGodsSummonWeight, ISerializationCallbackReceiver` | `amount`, `weight`, `_obscuredAmount`, `_obscuredWeight` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGodsUpgrade.cs` | `ConfigGodsUpgrade : BaseConfig, IConfigGodsUpgrade, IAutoConfigurable` | `strengthByRank`, `levels`, `infos`, `_godsLevelsConfig` | `GetStrength`, `GetGlobalStrengthMultipl`, `GetAbilityLevel`, `GetPromotePrice`, `GetPromoteReward`, `GetLevelUpPrice`, `GetLevelUpReward`, `GetAbilityRanks`, `CreateGodsLevelsConfig`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGodsUpgradeLevel.cs` | `ConfigGodsUpgradeLevel` | `level`, `price`, `reward`, `strengthMultiplier`, `globalStrengthMultiplier` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildBoss.cs` | `ConfigGuildBoss : BaseConfig, IConfigGuildBoss` | `bossType`, `bigIcon`, `banner`, `back`, `difficulties`, `startTime`, `activeMinutes`, `disableMinutes`, `_difficultiesCache` | `GetGuildBossDifficulty` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildBossCard.cs` | `ConfigGuildBossCard : IConfigGuildBossCard` | `card`, `weight`, `limit` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildBossDifficulty.cs` | `ConfigGuildBossDifficulty : BaseConfig, IConfigGuildBossDifficulty` | `difficulty`, `bossCard`, `bossHp`, `cardPoolTag`, `cards`, `reward`, `color`, `_randomCards` | `GetRandomCard` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildBossReward.cs` | `ConfigGuildBossReward : IConfigGuildBossReward` | `guildBossType`, `guildBossDifficulty`, `scoreMin`, `chestMin`, `scoreNormal`, `chestNormal`, `scoreGood`, `chestGood`, `scoreMax`, `chestMax` | `GetChest` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildBossUpgradeAfterBattle.cs` | `ConfigGuildBossUpgradeAfterBattle` | `difficulty`, `upgradeAfterBattle` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildBosses.cs` | `ConfigGuildBosses : BaseConfig, IConfigGuildBosses, IAutoConfigurable` | `bosses`, `upgradeAfterBattle`, `energyCost`, `energyCup`, `energyRegenBaseValue`, `_bossesCache`, `_upgradeAfterBattleCache` | `GetGuildBoss`, `GetUpgradeAfterBattle`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildDonation.cs` | `ConfigGuildDonation : IConfigGuildDonation` | `limitChapter`, `requestLimit`, `donationLimit`, `donationReward`, `rarityType` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildDonationLimits.cs` | `ConfigGuildDonationLimits : BaseConfig, IConfigGuildDonationLimits, IAutoConfigurable` | `configGuildDonations`, `_donationsLimitsDict` | `GetDonationHelpLimit`, `GetDonationRequestLimit`, `GetDonationLoot`, `Prepare`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildLevel.cs` | `ConfigGuildLevel : BaseConfig, IConfigGuildLevel, IAutoConfigurable` | `configGuildLevelDatas` | `GetGuildLevel`, `GetCurrentLevelExp`, `IsMaxGuildLevel`, `GetNextLevelExp`, `GetMaxExp`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildLevelData.cs` | `ConfigGuildLevelData : IConfigGuildLevelData` | `guildLevel`, `exp`, `rewards` | `IsValid` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildRole.cs` | `ConfigGuildRole` | `role`, `actions` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildShop.cs` | `ConfigGuildShop : BaseConfig, IConfigGuildShop, IAutoConfigurable` | `shopSlots`, `_shopBySlotCache` | `GetShopSlotsCountByLevel`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildShopSlot.cs` | `ConfigGuildShopSlot : IConfigGuildShopSlot, ISerializationCallbackReceiver` | `slotId`, `guildLevel`, `limit`, `price`, `payResourceType`, `isFree`, `freeSlotCooldown`, `glowColor`, `isHighlight`, `positionOrder`, `lootConfig`, `_obscuredLimit`, `_obscuredPrice`, `_obscuredPayResourceType` | `IsValid`, `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildWar.cs` | `ConfigGuildWar : BaseConfig, IConfigGuildWar, IConfigServer` | `main`, `leagues`, `rewards`, `locations`, `leaguesMM`, `winColor`, `lossColor`, `drawColor`, `totalDaysInSeason`, `maxSeasonsCount`, `minDaysForSeasonReward`, `energyCost`, `mvpPlacesCount`, `isForceTwoDecks`, `isLockPreviousWeekTab`, `maxAttacksCount`, `_winColorHex`, `_loseColorHex`, `_locationsCache` | `GetLeagueSpriteName`, `GetGuildDailyLootConfig`, `GetGuildDailyMvpLootConfig`, `GetGuildWeeklyRewardConfig`, `GetGuildWeeklyLootConfig`, `GetLeagueConfig`, `GetMvpRewardConfig`, `GetMapLocation`, `GetServerJson` |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildWarLeague.cs` | `ConfigGuildWarLeague : IConfigGuildWarLeague` | `league`, `guildCount`, `promotionCount`, `demotionCount`, `pointsMultiplier` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildWarLeagueMM.cs` | `ConfigGuildWarLeagueMM` | `league`, `day`, `place1`, `place2` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildWarMain.cs` | `ConfigGuildWarMain : IConfigGuildWarMain` | `warCycleTime`, `warStartTime`, `warEndTime`, `leaderboardUpdateTime`, `dailyRewardUpdateTime`, `champions`, `minChampsForWar`, `attackCooldown`, `slotPoints`, `initialPowerDiffPercent`, `powerDiffExpandStep`, `maxPowerDiffPercent`, `initialActivityDiffPercent`, `activityDiffExpandStep`, `maxActivityDiffPercent`, `guildScoreCoefficient` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildWarMapLocation.cs` | `ConfigGuildWarMapLocation : IConfigGuildWarMapLocation` | `position`, `localization`, `captureBonus`, `defenseSlots`, `isGods`, `prerequisites`, `_prerequisitesCache` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildWarReward.cs` | `ConfigGuildWarReward : IConfigGuildWarReward` | `reward`, `league`, `minPosition`, `maxPosition`, `loot` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuildWarShard.cs` | `ConfigGuildWarShard` | `shard`, `version`, `isDisable`, `configGuildWar` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigGuilds.cs` | `ConfigGuilds : BaseConfig, IConfigGuilds, IAutoConfigurable, IConfigServer` | `roles`, `maxGuildMembers`, `createGuildCostGem`, `iconBackCount`, `iconFrontCount`, `nameMaxCharacters`, `nameMixCharacters`, `changeGuildNamePrice`, `descriptionMaxCharacters`, `joinMessageMaxCharacters`, `announcementMaxCharacters`, `chatMaxCharacters`, `announcementCooldown`, `joinRejectBanDuration`, `killBanDuration`, `chatMessageLimit`, `guildSearchLimit`, `guildEditDelay`, `joinRequestTimeout`, `fragmentsHelpRequestCooldown`, `fragmentsHelpRequestTimeout`, `fragmentsHelpSpeedUpPrice`, `fragmentsHelpSpeedUpResourceType`, `legendarySundayStartTimeString`, `legendarySundayEndTimeString`, `legendarySundayStartDay`, `legendarySundayEndDay`, `configGuildDonationLimits`, `configGuildShop`, `guildBosses`, `configGuildLevel`, `configGuildWarDefault`, `configGuildWarShards`, `_rolesDictionary`, `_configGuildWarShardsCache`, `_legendarySundayStartTime`, `_legendarySundayEndTime` | `GetConfigGuildWar`, `IsGuildWarShardDisable`, `CheckRoleAction`, `IsLegendarySundayDay`, `GetConfigGuildWarShard`, `UpdateConfig`, `GetServerJson`, `GetConfigGuildWarObject` |
| `BlackDeck.Config/BlackDeck/Config/ConfigJsonConverter.cs` | `ConfigJsonConverter` | — | `GetJsonSerializerSettings`, `ToJson` |
| `BlackDeck.Config/BlackDeck/Config/ConfigLiveOps.cs` | `ConfigLiveOps : BaseConfig, IConfigLiveOps, IAutoConfigurable, IAutoValidatable, IConfigServer` | `liveOps`, `groups`, `calculatingMinutes`, `_liveOpsCache`, `_missionsCache`, `_missionsIndexCache`, `_liveOpsGroupCache`, `_liveOpsGroupMap`, `_groupToLiveOpsIdMap`, `regularGroupId` | `Initialize`, `ProcessGroups`, `GetLiveOps`, `GetMission`, `GetMission`, `GetLiveOpsIdsByGroupId`, `GetLiveOpsGroup`, `IsValidLiveOpsVersion`, `GetLiveOpsIdsByGroup`, `UpdateConfig`, `ProcessSeasonEvents`, `GetServerJson`, `OverrideEventsDateTime` |
| `BlackDeck.Config/BlackDeck/Config/ConfigLiveOpsBattlePass.cs` | `ConfigLiveOpsBattlePass : BaseConfig, IConfigLiveOpsBattlePass, ISerializationCallbackReceiver` | `commonData`, `tournamentData`, `_obscuredLevelUnlockPrice`, `_obscuredLevelsUnlockPrice5`, `_obscuredLevelsUnlockPrice10` | `GetTournamentRulesKey`, `OnBeforeSerialize`, `OnAfterDeserialize`, `UpdateData`, `UpdateData`, `ValidateFields` |
| `BlackDeck.Config/BlackDeck/Config/ConfigLiveOpsBotsTable.cs` | `ConfigLiveOpsBotsTable : BaseConfig, IConfigLiveOpsBotsTable` | `startBotsPointsValue`, `startValueCorrection`, `screenOpenCorrection`, `groupFillingStartPercent`, `groupFillingTime`, `leaderboardRefreshTime`, `pointsValues`, `pointsWeights` | `UpdateData` |
| `BlackDeck.Config/BlackDeck/Config/ConfigLiveOpsBotsTableRaw.cs` | `ConfigLiveOpsBotsTableRaw : ConfigLiveOpsBotsTable, ISerializationCallbackReceiver` | `rawData` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/ConfigLiveOpsEvent.cs` | `ConfigLiveOpsEvent : IConfigLiveOpsEvent` | `eventId`, `active`, `startTime`, `duration`, `announcementTime`, `postLeaderboardDuration`, `eventType`, `groupId`, `isGodsEvent`, `isNewbieEvent`, `configTable`, `minActiveDay`, `minRank`, `metaData`, `rulesTable`, `leaderboard`, `missions`, `loot`, `summon`, `battlePass`, `botsTable`, `templeRaiding`, `configShop`, `trophyRoad`, `season`, `popUpBlockingEventIds`, `_announcementTime`, `_endTime`, `_calculatingResultsTime`, `_postLeaderboardTime`, `_calculatingMinutes`, `_playerData`, `_missionsCache` | `Initialize`, `IsPopUpBlocked`, `SetLiveOpsStartEndTime`, `GetMission` |
| `BlackDeck.Config/BlackDeck/Config/ConfigLiveOpsEventMetaData.cs` | `ConfigLiveOpsEventMetaData` | `localizationKey`, `listImage`, `popupImage`, `eventIcon`, `eventPointsIcon`, `summonType`, `counter`, `multiplier`, `minStage`, `minDeckPower`, `minArenaLeague`, `leaderboardSize`, `backListImageColor`, `pointsLimitMult`, `exist6StarsCard`, `shopEventId`, `softCurrency`, `minActiveDay`, `minRank`, `eventId` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigLiveOpsGroup.cs` | `ConfigLiveOpsGroup : IConfigLiveOpsGroup` | `groupId`, `groupPanelTag`, `backgroundImage`, `tabButtonImage`, `eventButtonImage`, `priority`, `needShowSingleButton`, `blockAlertsTypes` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigLiveOpsLeaderboard.cs` | `ConfigLiveOpsLeaderboard : IConfigLiveOpsLeaderboard` | `minPosition`, `maxPosition`, `loot` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigLiveOpsSummon.cs` | `ConfigLiveOpsSummon : BaseConfig, IConfigLiveOpsSummon, ISerializationCallbackReceiver` | `spacialTileBackground`, `spacialIcon`, `spacialBackground`, `summonResource`, `featuredSoftCurrency`, `featuredCurrencyPrice`, `featuredCurrencyCategory`, `goPlaces`, `chip3DName`, `summonPanelsConfig`, `summonPanels`, `_obscuredFeaturedCurrencyPrice` | `GetSummonPanel`, `OnBeforeSerialize`, `OnAfterDeserialize`, `HasCard`, `GetCards` |
| `BlackDeck.Config/BlackDeck/Config/ConfigLiveOpsSummonRaw.cs` | `ConfigLiveOpsSummonRaw : ConfigLiveOpsSummon` | `summonProbability`, `summonCards`, `summonCurrency` | `OnAfterDeserialize`, `CreteSummonPanels`, `CreteSummonPanel` |
| `BlackDeck.Config/BlackDeck/Config/ConfigLootFactorMiniGame.cs` | `ConfigLootFactorMiniGame : IConfigLootFactorMiniGame` | `_factorType`, `_factorValue` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigLootMiniGame.cs` | `ConfigLootMiniGame : IConfigLootMiniGame` | `_lootImage`, `_transformationImage`, `_lootFactor` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigLoreViewRewards.cs` | `ConfigLoreViewRewards : BaseConfig, IConfigLoreViewRewards, IAutoConfigurable` | `loots` | `GetRewardAtRank`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigLuckyBoard.cs` | `ConfigLuckyBoard : BaseConfig, IConfigLuckyBoard` | `bestRewardSlots` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigMiniGame.cs` | `ConfigMiniGame : BaseConfig, IConfigMiniGame, ISerializationCallbackReceiver` | `_closable`, `_allyCard`, `_steps`, `_reward`, `_mode`, `_stepsRaw` | `Initialize`, `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/ConfigMiniGames.cs` | `ConfigMiniGames : BaseConfig, IConfigMiniGames, IAutoConfigurable` | `_isActive`, `_withoutTutorialFingerPuzzleLevel`, `_configLoadingMiniGameClassic`, `_configLoadingMiniGameMahjong`, `_configBattlePuzzles` | `ReadClassicSteps`, `ReadMahjongSteps`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConfigNotification.cs` | `ConfigNotification : IConfigNotification` | `notificationType`, `localizeKey`, `param`, `morningAddiction`, `lockFeature` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigNotifications.cs` | `ConfigNotifications : BaseConfig, IConfigNotifications` | `morningNotifications`, `eveningNotifications`, `timerNotifications` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigRemoteAssets.cs` | `ConfigRemoteAssets : BaseConfig, IConfigRemoteAssets, IEnumerable<(string, string)>, IEnumerable` | `localLinkMap`, `_localLinkMap` | `GetEnumerator`, `TryGetSpriteMock` |
| `BlackDeck.Config/BlackDeck/Config/ConfigRulesTableRow.cs` | `ConfigRulesTableRow : IConfigRulesTableRow` | `rowType`, `titleColumnText`, `mergedTitleColumnImageText`, `column1`, `column2`, `column3`, `column4`, `column5`, `column6`, `column7`, `column8`, `column9`, `column10`, `columns` | `ValidateColumns` |
| `BlackDeck.Config/BlackDeck/Config/ConfigSeason.cs` | `ConfigSeason : BaseConfig, IConfigSeason, ISerializationCallbackReceiver` | `relatedEvents`, `seasonCardSchedule`, `newCards`, `oldPromoCards`, `hubPromoCards`, `relatedEventsRaw`, `newCardsRaw`, `oldPromoCardsRaw`, `hubPromoCardsRaw`, `backgroundImage`, `particlesTag`, `backLightColor` | `OnBeforeSerialize`, `OnAfterDeserialize`, `Validate`, `SetCardsAvailability` |
| `BlackDeck.Config/BlackDeck/Config/ConfigShop.cs` | `ConfigShop : BaseConfig, IConfigShop` | `shopId`, `background`, `banner`, `icon`, `topPanelResources`, `refreshTime`, `products`, `isFindButtonEnabled`, `findButtonIcon`, `findButtonResourceType`, `isAutoUpdateFromCSV` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigShopPacks.cs` | `ConfigShopPacks : IConfigShopPacks` | `_shopPacksMap`, `_shopPacksProductIdMap`, `_shopConfigMap`, `_shopByShopPackIdMap` | `GetPacks`, `Get`, `GetShop`, `GetIdForProductId`, `GetShopByPackId` |
| `BlackDeck.Config/BlackDeck/Config/ConfigStatisticCondition.cs` | `ConfigStatisticCondition : IConfigStatisticCondition` | `Operators`, `key`, `condition`, `targetValue` | `Check`, `GetOperator` |
| `BlackDeck.Config/BlackDeck/Config/ConfigStepMiniGame.cs` | `ConfigStepMiniGame : IConfigStepMiniGame` | `_enemies` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigSubscribe.cs` | `ConfigSubscribe : BaseConfig, IConfigSubscribe` | `subscriptions`, `_subscriptionsMap` | `TryGetSubscriptionById` |
| `BlackDeck.Config/BlackDeck/Config/ConfigTempleRaiding.cs` | `ConfigTempleRaiding : BaseConfig, IConfigTempleRaiding` | `currencyCategory`, `currency`, `randomLootPackage`, `randomLootDropRate`, `shopCategory`, `startCurrencyValue`, `compensationCurrency`, `compensationRate`, `stages` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigTempleRaidingStage.cs` | `ConfigTempleRaidingStage : IConfigTempleRaidingStage` | `doorId`, `fieldWidth`, `fieldHeight`, `lootPackage`, `backgroundColor` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigTextInputValidator.cs` | `ConfigTextInputValidator : BaseConfig, IConfigTextInputValidator` | `validatorDatas`, `domainPattern`, `STRING_CHECK_PATTERN` | `ValidateInputString`, `IsInputContainDomain`, `ValidateInputChar`, `IsValidCharacter`, `IsValidAsianCharacter` |
| `BlackDeck.Config/BlackDeck/Config/ConfigTraits.cs` | `ConfigTraits : BaseConfig, IConfigTraits, IAutoConfigurable` | `epicLevels`, `legendaryLevels`, `configTraitsImplementation` | `UpdateConfig`, `IsSupportTraits`, `GetTraitConfig`, `GetTraitConfigs`, `TraitLevelMax` |
| `BlackDeck.Config/BlackDeck/Config/ConfigTribe.cs` | `ConfigTribe` | `TAG_FIELD`, `ICON_FIELD`, `tag`, `icon` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigTribes.cs` | `ConfigTribes : BaseConfig, IConfigTribes` | `localizationPrefix`, `tribes`, `_allTribes`, `_tribeMap` | `TryGetTribe`, `TryGetTribe`, `CreateTribeMap` |
| `BlackDeck.Config/BlackDeck/Config/ConfigTrophyRoad.cs` | `ConfigTrophyRoad : BaseConfig, IConfigTrophyRoad, ISerializationCallbackReceiver` | `backgroundColor`, `mainColor`, `extraColor1`, `extraColor2`, `hubPanelColor`, `hubPatternColor`, `hubLightColor`, `hubParticleColor`, `specialRewards`, `progressSoftCurrencyId`, `hoursToCollectRewards`, `specialRewardsRaw`, `bonusLootConfig` | `Setup`, `OnBeforeSerialize`, `OnAfterDeserialize`, `Validate` |
| `BlackDeck.Config/BlackDeck/Config/ConfigTutorialCustomLogicBase.cs` | `ConfigTutorialCustomLogicBase : BaseConfig, IConfigTutorialCustomLogic` | — | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigTutorialCustomLogicCompleteStage.cs` | `ConfigTutorialCustomLogicCompleteStage : ConfigTutorialCustomLogicBase` | `stageId` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigTutorialCustomLogicExitToMainMenu.cs` | `ConfigTutorialCustomLogicExitToMainMenu : ConfigTutorialCustomLogicBase` | — | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigTutorialCustomLogicReceiveEssence.cs` | `ConfigTutorialCustomLogicReceiveEssence : ConfigTutorialCustomLogicBase` | — | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigTutorialCustomLogicReceiveResources.cs` | `ConfigTutorialCustomLogicReceiveResources : ConfigTutorialCustomLogicBase` | `resources` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigTutorialCustomLogicTutorialStage20_EquipmentEquip.cs` | `ConfigTutorialCustomLogicTutorialStage20_EquipmentEquip : ConfigTutorialCustomLogicBase` | — | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigTutorialStage.cs` | `ConfigTutorialStage : BaseConfig, IConfigTutorialStage, IConfigTutorialBase` | `isMain`, `steps`, `stepStart`, `stepSave`, `stageSettings`, `stageResultLoot`, `stageResultLevel`, `stageTurns`, `overrideCardItemId`, `isGuild`, `guildRoleAction` | `ToString`, `Init` |
| `BlackDeck.Config/BlackDeck/Config/ConfigTutorialStageBattleTurn.cs` | `ConfigTutorialStageBattleTurn : IConfigTutorialStageBattleTurn` | `turn`, `slotSelected`, `slotAttacked` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigTutorialStep.cs` | `ConfigTutorialStep : BaseConfig, IConfigTutorialStep, IConfigTutorialBase` | `conditionPlace`, `conditionPhase`, `lockFeature`, `conditionGameMode`, `conditionBattleTurn`, `conditionStage`, `conditionRank`, `conditionLastStage`, `conditionClaimMission`, `conditionNotClaimedMission`, `conditionNotCompleteMission`, `conditionCheckIsBanned`, `conditionIsHaveGuild`, `conditionIsAvailableGuildWars`, `conditionGuildRole`, `conditionIsChampion`, `conditionIsCurrentWarChampion`, `conditionIsCheckAutoChampions`, `conditionExistCard`, `conditionCards`, `conditionAutoEquipDecks`, `customConditionType`, `canvasMode`, `items`, `showDelay`, `infoText`, `infoPosition`, `tooltipText`, `tooltipPosition`, `scaleOverride`, `battlePause`, `battlePauseDelay`, `customLogic`, `pressToComplete`, `conditionCompletePlace`, `conditionCompletePhase`, `conditionNotSkipStep`, `skipStep`, `longTapEnabled`, `skipIfNoItems`, `completeAllIfNotError`, `resetAll` | `Init`, `ToString` |
| `BlackDeck.Config/BlackDeck/Config/ConfigTutorialStepItem.cs` | `ConfigTutorialStepItem : IConfigTutorialItem` | `id`, `autoPosition`, `arrowType`, `arrowDirection`, `arrowPosition`, `infoText`, `infoPosition`, `canInteract`, `pressToComplete`, `mayBeMissing` | — |
| `BlackDeck.Config/BlackDeck/Config/ConfigWheelOfFortune.cs` | `ConfigWheelOfFortune : BaseConfig, IConfigWheelOfFortune, ISerializationCallbackReceiver` | `goldRewards`, `silverRewards`, `goldSpinPrice`, `firstSilverRewards`, `firstGoldRewards`, `rawData`, `_obscuredGoldSpinPrice` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/ConfigWheelOfFortuneItem.cs` | `ConfigWheelOfFortuneItem : IConfigWheelOfFortuneItem, IDataLootConfig, ISerializationCallbackReceiver` | `mode`, `parameterA`, `parameterB`, `parameterC`, `weight`, `_obscuredMode`, `_obscuredParameterA`, `_obscuredParameterB`, `_obscuredParameterC`, `_obscuredWeight` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/ConfigWheelOfFortuneRaw.cs` | `ConfigWheelOfFortuneRaw` | `price`, `firstSilverReward`, `firstGoldReward` | — |
| `BlackDeck.Config/BlackDeck/Config/ConverterConfig.cs` | `ConverterConfig : BaseConfig, IConfigConverter, IAutoConfigurable, ISerializationCallbackReceiver` | `rarityToSunShardsAmounts`, `rarityToSunShardsPrices`, `items`, `converterRankRarities`, `_obscuredRarityToSunShardsAmounts`, `_obscuredRarityToSunShardsPrices` | `OnBeforeSerialize`, `OnAfterDeserialize`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ConverterItemConfig.cs` | `ConverterItemConfig : IConfigConverterItem, ISerializationCallbackReceiver` | `id`, `category`, `inputResource`, `inputAmount`, `outputResource`, `outputAmount`, `_obscuredInputResource`, `_obscuredInputAmount`, `_obscuredOutputResource`, `_obscuredOutputAmount` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/ConverterRankRarity.cs` | `ConverterRankRarity` | `id`, `ranks` | — |
| `BlackDeck.Config/BlackDeck/Config/DailyEventConfig.cs` | `DailyEventConfig : IDailyEventConfig` | `eventID`, `unlockAtRank`, `startDate`, `cycleHrs`, `durationHrs`, `priority`, `showInactive`, `localizeKey`, `eventBannerImageID`, `backgroundInGameImageID`, `subtitleBackColor`, `availableCardTags`, `eventIcons`, `enemyCards`, `loot`, `recommendPower` | — |
| `BlackDeck.Config/BlackDeck/Config/DailyEventsConfigs.cs` | `DailyEventsConfigs : BaseConfig, IConfigDailyEvents, IAutoConfigurable` | `towerFirstConst`, `towerSecondConst`, `towerBuckets`, `towerFloors`, `towerCheckPoints`, `_towerFloors` | `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/DailyRewardsConfig.cs` | `DailyRewardsConfig : BaseConfig, IConfigDailyRewards, IAutoConfigurable` | `lineDays`, `blockDays`, `rewards` | `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/DataAI.cs` | `DataAI : IDataAI` | `mode`, `level`, `perfectChance`, `errorChance`, `rangedMultiplier`, `aggressiveness` | — |
| `BlackDeck.Config/BlackDeck/Config/DataCardUpgradeAfterBattleConfig.cs` | `DataCardUpgradeAfterBattleConfig : IDataCardUpgradeAfterBattleConfig, ISerializationCallbackReceiver` | `winExp`, `looseExp`, `_obscuredWinExp`, `_obscuredLooseExp` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/DataConfig.cs` | `DataConfig : BaseConfig, IConfigData, IAutoConfigurable` | `inAppPricesList`, `inSubscribePricesList`, `externalPurchaseBonusData`, `ranksData`, `defaultCardIds`, `defaultDeck`, `defaultLevelOpen`, `defaultResources`, `_defaultResources`, `_defaultDeck` | `GetResourceStartValue`, `GetExpToRank`, `GetExpSumToRank`, `ClampExpToRank`, `GetRank`, `UpdateConfig`, `CreateInAppProductsConfig`, `IsExternalShopAvailable` |
| `BlackDeck.Config/BlackDeck/Config/DataMoneyBox.cs` | `DataMoneyBox : IDataMoneyBox` | `id`, `startValue`, `capacity`, `campaignReward`, `towerReward`, `dungeonReward`, `arenaReward` | — |
| `BlackDeck.Config/BlackDeck/Config/DataRedirect.cs` | `DataRedirect : IDataRedirect` | `redirectZone`, `redirectTypes` | — |
| `BlackDeck.Config/BlackDeck/Config/DataResource.cs` | `DataResource : IDataResource, ISerializationCallbackReceiver` | `resourceType`, `count`, `_obscuredResourceType`, `_obscuredCount` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/DataSegment.cs` | `DataSegment : IDataSegment` | `id`, `groups`, `onSegmetnEnterActions`, `onSegmetnLeftActions`, `isPaymentSegment` | — |
| `BlackDeck.Config/BlackDeck/Config/DataSegmentCondition.cs` | `DataSegmentCondition : IDataSegmentCondition` | `segmentConditionCompare`, `statistic`, `value` | — |
| `BlackDeck.Config/BlackDeck/Config/DataSegmentConditionsGroup.cs` | `DataSegmentConditionsGroup : IDataSegmentConditionsGroup` | `conditionsions` | — |
| `BlackDeck.Config/BlackDeck/Config/DataSegmentsConfig.cs` | `DataSegmentsConfig : BaseConfig, IConfigDataSegments` | `segments` | — |
| `BlackDeck.Config/BlackDeck/Config/DataSheet.cs` | `DataSheet : IDataSheet` | `name`, `tableID`, `contentsSheetID` | — |
| `BlackDeck.Config/BlackDeck/Config/DataSprite.cs` | `DataSprite : IDataSprite` | `id`, `index` | — |
| `BlackDeck.Config/BlackDeck/Config/DataSummonCard.cs` | `DataSummonCard : IDataSummonCard` | `rarity`, `cards` | — |
| `BlackDeck.Config/BlackDeck/Config/DataSummonEvent.cs` | `DataSummonEvent : IDataSummonEvent` | `id`, `absStartDateStr`, `cycleHrs`, `durationHrs`, `localizeKeyName`, `bannerImageID`, `descriptionColor`, `summonCard`, `summonWeights`, `priceX1`, `priceX10`, `groupChances`, `groupChancesID` | — |
| `BlackDeck.Config/BlackDeck/Config/DataSummonEventProgress.cs` | `DataSummonEventProgress : IDataSummonEventProgress` | — | `SetEndTime`, `SetState` |
| `BlackDeck.Config/BlackDeck/Config/DataSummonItem.cs` | `DataSummonItem : IDataSummonItem, ISerializationCallbackReceiver` | `rarity`, `firstCycleMultiplier`, `indexesWeights`, `cards`, `_obscuredWeightsSum`, `_obscuredRarity` | `AddIndexWeight`, `SortIndexesWeights`, `GetFirstCycleIndex`, `GetRandomIndex`, `GetChance`, `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/DataSummonPanelConfig.cs` | `DataSummonPanelConfig : IDataSummonPanelConfig, ISerializationCallbackReceiver` | `name`, `items`, `price`, `price10`, `_obscuredPrice`, `_obscuredPrice10` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/DataSummonPanels.cs` | `DataSummonPanels : IDataSummonPanel` | `namePanel`, `backgroundColor`, `shadowColor`, `imageShadowColor`, `timerStyleType`, `summonCards` | `SetSummonCards` |
| `BlackDeck.Config/BlackDeck/Config/DevConfigMailLauncher.cs` | `DevConfigMailLauncher : BaseConfig` | `MailConfig`, `Versions` | `IsMailConfigValid` |
| `BlackDeck.Config/BlackDeck/Config/DungeonChapter.cs` | `DungeonChapter : CampaignChapter, IConfigDungeonChapter, IConfigCampaignChapter` | `id`, `mapIconId`, `mapIconColor`, `hubId`, `cardTags`, `energy` | — |
| `BlackDeck.Config/BlackDeck/Config/DungeonConfig.cs` | `DungeonConfig : IDungeonConfig` | `info`, `dungeonParams` | — |
| `BlackDeck.Config/BlackDeck/Config/DungeonConfigInfo.cs` | `DungeonConfigInfo` | `id`, `rankUnlock`, `initialUnlock`, `unlockGems`, `unlockPeriod`, `icon`, `image`, `durationCycles` | — |
| `BlackDeck.Config/BlackDeck/Config/DungeonDurationCycle.cs` | `DungeonDurationCycle : IDungeonDurationCycle` | `startDate`, `cycle`, `duration` | `GetCountCycles`, `CycleStart`, `GetDataCycle` |
| `BlackDeck.Config/BlackDeck/Config/DungeonsConfig.cs` | `DungeonsConfig : CampaignConfig, IConfigDungeons, IConfigCampaign` | `dungeonsData`, `isDungeonFactionsLocked`, `_stagesById`, `dungeonsDataCache`, `_dungeonStages` | `GetDungeonDataById`, `GetChapter`, `Init`, `GetStageData`, `GetStage`, `GetStages` |
| `BlackDeck.Config/BlackDeck/Config/EntitySerializer.cs` | `EntitySerializer` | `_scriptableObjects`, `_namingStrategy`, `_timeLog`, `typeFullNameKey`, `nameKey`, `nameRef`, `nameValue`, `_fields`, `_instanceMap` | `Init`, `ToObject`, `CreateObject`, `InitObject`, `ChangeType`, `ChangeType`, `ChangeType`, `CreateInstance`, `TryApplyRef`, `ApplyRef`, `GetSerializeFilds`, `GetFieldInfoWithKey`, `IsCollection`, `ParsEnum`, `GetType`, `ParseCollection`, `InitInstance`, `CallAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/EventTowerCheckPoint.cs` | `EventTowerCheckPoint : IEventTowerCheckPoint` | `fromFloor`, `toFloor`, `cagedUnitLevel`, `monolithHealProgress`, `monolithHealFinal`, `monolithBuff`, `monolithFire`, `monolithPoison`, `goldReward`, `chestReward`, `chestFinalReward`, `checkPointReward` | — |
| `BlackDeck.Config/BlackDeck/Config/EventTowerFloor.cs` | `EventTowerFloor : IEventTowerFloor, ISerializationCallbackReceiver` | `minBucket`, `maxBucket`, `unitLevel`, `_obscuredMinBucket`, `_obscuredMaxBucket`, `_obscuredUnitLevel` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/EvolveClassPointsBonus.cs` | `EvolveClassPointsBonus : IEvolveClassPointsBonus, ISerializationCallbackReceiver` | `RarityType`, `Rank2`, `Rank3`, `Rank4`, `Rank5`, `Rank6`, `_obscuredRarityType`, `_obscuredRank2`, `_obscuredRank3`, `_obscuredRank4`, `_obscuredRank5`, `_obscuredRank6` | `GetBonus`, `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/ExternalPurchaseBonus.cs` | `ExternalPurchaseBonus` | `id`, `bonus` | — |
| `BlackDeck.Config/BlackDeck/Config/FightAnimationDataConfig.cs` | `FightAnimationDataConfig : BaseConfig, IConfigFightAnimationData` | `speedForward_M`, `speedBack_M`, `scaleForward_M`, `scaleBack_M`, `easeForward_M`, `easeBack_M`, `speed_R`, `ease_R`, `scale_R`, `scaleTimeForward_R`, `scaleTimeBack_R`, `scaleDelay_R`, `scaleTarget`, `scaleTimeTarget`, `shakeTimeTarget`, `shakePowerTarget`, `shakeVibrateTarget`, `shakeDurationUI`, `shakeStrengthUI`, `shakeVibrateUI`, `guildBossShakeDurationUI`, `guildBossShakeStrengthUI`, `guildBossShakeVibrateUI`, `guildBossShakeRandomnessUI` | — |
| `BlackDeck.Config/BlackDeck/Config/FragmentSummonCardConfig.cs` | `FragmentSummonCardConfig : IFragmentSummonCardConfig, ISerializationCallbackReceiver` | `cardId`, `rank`, `shardPrice`, `shardSources`, `isEmptyShardSources`, `limit`, `inRarityPool`, `tradable`, `_obscuredShardPrice` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/FragmentSummonConfig.cs` | `FragmentSummonConfig : BaseConfig, IAutoConfigurable, IFragmentSummonConfig, ISerializationCallbackReceiver` | `fragmentSummon`, `ranksList`, `universalShardSources` | `Get`, `OnBeforeSerialize`, `OnAfterDeserialize`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/FuseCardConfig.cs` | `FuseCardConfig : IConfigFuseCard` | `id`, `cardId`, `fusionType`, `mainFusion`, `fusionLimit`, `startTime`, `duration`, `minActiveDay`, `resourcesList` | — |
| `BlackDeck.Config/BlackDeck/Config/FusionConfig.cs` | `FusionConfig : BaseConfig, IConfigFusion, IAutoConfigurable` | `fusionCardConfig` | `Get`, `GetAllMainFuses`, `GetSubFuses`, `HaseFuseWithId`, `GetResources`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/FusionConfigSlots.cs` | `FusionConfigSlots : IConfigFuseResources` | `cardId`, `level`, `rank`, `ascension` | — |
| `BlackDeck.Config/BlackDeck/Config/GameDataConfig.cs` | `GameDataConfig : BaseConfig, IConfigGameData` | `adConfig`, `fightAnimationDataConfig`, `arenaPresetConfig` | — |
| `BlackDeck.Config/BlackDeck/Config/GemMineLevel.cs` | `GemMineLevel : IGemMineLevel` | `upgradePrice`, `resourcePerDay`, `resourceCap` | `GetRegenTime` |
| `BlackDeck.Config/BlackDeck/Config/GlobalConfig.cs` | `GlobalConfig : BaseConfig, IConfigGlobal, IAutoConfigurable` | `complete`, `main`, `data`, `ai`, `dailyRewards`, `activityRewards`, `dailyEvents`, `loot`, `offersData`, `pvp`, `summon`, `cardUpgrade`, `fuseConfig`, `dataSegmentsConfig`, `configEquipment`, `lootPackagesConfig`, `rankLocksConfig`, `configLoreViewRewards`, `configMiniGames`, `configGodsSummon`, `tutorialStages`, `liveOpsConfig`, `adRewards`, `adInterstitial`, `configFoil`, `configGuilds`, `wheelOfFortune`, `remoteAssets`, `subscriptions`, `configLuckyBoard`, `avatars`, `configDecks`, `configBeta`, `compensations`, `configGods`, `configTraits`, `converterConfig`, `shops`, `cardSkins`, `_shopPacks`, `bosses`, `heroes`, `units`, `transformations`, `campaignSpecialUnits`, `towerSpecialUnits`, `gods`, `altars`, `abilities`, `campaign`, `dungeons`, `missionsConfigs`, `townHallConfig`, `passiveIncomeBuildingsConfig`, `market`, `notifications`, `fragmentSummonConfig`, `antiCheatConfig`, `antiCheatIntervalConfig`, `configGodsUpgrade`, `configAltarsUpgrade`, `configTags`, `configTribes`, `configTextInputValidator`, `configSoftCurrency`, `codeContainerJint`, `gameData` | `GetAllShopConfigs`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/GroupUpdateTime.cs` | `GroupUpdateTime` | `group`, `updateTime` | — |
| `BlackDeck.Config/BlackDeck/Config/HardLocalization.cs` | `HardLocalization` | — | `Get` |
| `BlackDeck.Config/BlackDeck/Config/InAppPrices.cs` | `InAppPrices : IInAppPrices, ISerializationCallbackReceiver` | `id`, `price`, `_obscuredPrice` | `OnBeforeSerialize`, `OnAfterDeserialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/InAppProductsConfig.cs` | `InAppProductsConfig : IInAppProductsConfig, IConfigServer` | `inAppPricesList`, `inSubscribePricesList`, `_subscriptionHashSet` | `IsSubscriptionProduct`, `GetServerJson` |
| `BlackDeck.Config/BlackDeck/Config/InfoData.cs` | `InfoData` | `Rank`, `Price`, `Reward` | — |
| `BlackDeck.Config/BlackDeck/Config/ItemCraftingMaterials.cs` | `ItemCraftingMaterials : IItemCraftingMaterials` | `craftingMaterial`, `count` | — |
| `BlackDeck.Config/BlackDeck/Config/ItemMap.cs` | `ItemMap` | `Item`, `Quantity`, `day_1`, `day_2`, `day_3`, `day_4`, `day_5`, `day_6`, `day_7`, `day_14`, `day_30`, `allTime` | — |
| `BlackDeck.Config/BlackDeck/Config/JsonSchemaCreator.cs` | `JsonSchemaCreator` | `_namingStrategy`, `_fields`, `_allTypes`, `_generatedTypes`, `_availableTypes`, `_typesMap`, `_allJsonFileTypes`, `_env` | `Run`, `GenerateSchema`, `CreteSchemaFile`, `SetSchemaForJson`, `GenerateSchema`, `MapJsonTypes`, `MapType`, `GetSchemaForUnknownType`, `GetSchemaForType`, `GetPropertiesForType`, `GetPropSchema`, `GetAllJsonFiles`, `GetAllInternalJsonFiles`, `GetAllExternalJsonFiles`, `GetSerializeFields`, `GetFieldInfoWithKey`, `GetRefPath`, `GetAllTypes` |
| `BlackDeck.Config/BlackDeck/Config/ListDeckCardWrapper.cs` | `ListDeckCardWrapper : IListDeckCardWrapper` | `_cards` | — |
| `BlackDeck.Config/BlackDeck/Config/LiveOpsBattlePassCommonData.cs` | `LiveOpsBattlePassCommonData` | `backgroundColor`, `defaultOfferId`, `premiumOfferId`, `levelExp`, `firstBonusLevel`, `bonusLevelRepeat`, `adsCooldown`, `adsViewExp`, `levelUnlockPrice`, `levelsUnlockPrice5`, `levelsUnlockPrice10` | — |
| `BlackDeck.Config/BlackDeck/Config/LiveOpsBattlePassTournamentData.cs` | `LiveOpsBattlePassTournamentData` | `tournamentId`, `tournamentUnlockLevel`, `isAnyPassTournament`, `isDefaultTournament`, `isPremiumTournament` | — |
| `BlackDeck.Config/BlackDeck/Config/LiveOpsBotsTableCommonData.cs` | `LiveOpsBotsTableCommonData` | `startBotsPointsValue`, `startValueCorrectionMin`, `startValueCorrectionMax`, `screenOpenCorrectionMin`, `screenOpenCorrectionMax`, `groupFillingStartPercent`, `groupFillingTime`, `leaderboardRefreshTime`, `pointsValues`, `pointsWeights` | — |
| `BlackDeck.Config/BlackDeck/Config/LiveOpsSchemaUtils.cs` | `LiveOpsSchemaUtils` | — | `SaveSchemes`, `GetRangeFromCoordinates`, `GetColumnLetter` |
| `BlackDeck.Config/BlackDeck/Config/LiveOpsSummonCardsRaw.cs` | `LiveOpsSummonCardsRaw` | `rarity`, `cards` | — |
| `BlackDeck.Config/BlackDeck/Config/LiveOpsSummonCommonData.cs` | `LiveOpsSummonCommonData` | `localizationKey`, `spacialTileBackground`, `spacialIcon`, `spacialBackground`, `backgroundColor`, `shadowColor`, `imageShadowColor`, `price1`, `price10`, `summonResourceType`, `featuredCurrencyCategory`, `featuredCurrencyPrice`, `chip3DName`, `goPlaces` | — |
| `BlackDeck.Config/BlackDeck/Config/LiveOpsSummonProbabilityRaw.cs` | `LiveOpsSummonProbabilityRaw` | `rarity`, `firstCycleMult`, `probability` | — |
| `BlackDeck.Config/BlackDeck/Config/LocalJsonConfigParser.cs` | `LocalJsonConfigParser` | — | `ReadAll`, `ReadJson`, `ReplaceRefs` |
| `BlackDeck.Config/BlackDeck/Config/LoreViewRewardConfig.cs` | `LoreViewRewardConfig : ILoreViewRewardConfig` | `rank`, `loot` | — |
| `BlackDeck.Config/BlackDeck/Config/MainConfig.cs` | `MainConfig : BaseConfig, IConfigMain` | `maxPackageSize`, `maxPackageSizeNakama`, `syncDelayPassive`, `syncDelayActive`, `deckSyncDelay`, `activeOnPay`, `activeOnLink`, `activeOnArena`, `units`, `redirectsData`, `possibleLootArena`, `possibleLootDungeons`, `possibleLootDungeonsCustom`, `possibleLootTowerCustom`, `useLegacyGetProfileLogic`, `changeNamePrice`, `minNameCharacters`, `maxNameCharacters`, `startCoins`, `skipCraftGems`, `towerCloseDelay`, `towerSkipDelay`, `maxDynamicPowerShift`, `strengthMultiplier`, `strengthMultiplierEpic`, `strengthMultiplierLegendary`, `staminaCanOverflow`, `staminaRegenBaseValue`, `staminaArenaRegenBaseValue`, `commonChipRegenBaseValue`, `towerStaminaRegenBaseValue`, `arenaFreeRefreshBaseValue`, `fortuneSpinRefreshBaseValue`, `maxUnitsSlots`, `maxHeroesSlots`, `autoplayAvailableStartChapter`, `regenerationSkipTicketsCount`, `xpBoostProc`, `maxStaminaArena`, `towerPriceData`, `activeDaysHistoryLength`, `maxDungeonsAllEnergy`, `maxDungeonsFactionEnergy`, `modifierA`, `modifierB`, `modifierC`, `evolutionRatio`, `supportMail`, `subjectMail`, `whiteColor`, `greenColor`, `redColor`, `blackColor`, `yellowColor`, `violetColor`, `missionOpenColor`, `missionCompleteColor`, `missionPreview`, `defaultAbilityColor`, `epicAbilityColor`, `legendaryAbilityColor`, `foilAbilityColor`, `rarityColors`, `codexWindow`, `summonWindow`, `liveOpsRewardWindow`, `offerWindow`, `fragmentWindow`, `possibleLoot`, `receivedLoot`, `summonResult`, `guildWindow`, `groupUpdateTimes`, `_groupUpdateTimes` | `RedirectData`, `GetColor`, `GetSkillColor`, `GetGroupUpdateTime` |
| `BlackDeck.Config/BlackDeck/Config/MarketConfig.cs` | `MarketConfig : BaseConfig, IConfigMarket, IAutoConfigurable` | `refreshConfig`, `marketSlotsConfigs`, `marketGenerationConfigs`, `priceSelectorConfigs` | `GetGenerationMinMaxSlot`, `GetPrice`, `GetRandomValue`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/MarketGenerationConfig.cs` | `MarketGenerationConfig : IConfigMarketGeneration` | `id`, `minSlot`, `maxSlot`, `weight`, `isUnique`, `priceSelector`, `generationCap`, `monthlyCap`, `loot` | — |
| `BlackDeck.Config/BlackDeck/Config/MarketPriceSelectorConfig.cs` | `MarketPriceSelectorConfig : IConfigMarketPriceSelector` | `id`, `priceInfo` | — |
| `BlackDeck.Config/BlackDeck/Config/MarketPriceWeightConfig.cs` | `MarketPriceWeightConfig : IConfigMarketPriceWeight, ISerializationCallbackReceiver` | `price`, `weight`, `_obscuredPrice`, `_obscuredWeight` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/MarketRefreshConfig.cs` | `MarketRefreshConfig : IConfigRefreshMarket, ISerializationCallbackReceiver` | `cooldown`, `price`, `_obscuredPrice` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/MarketSlotConfig.cs` | `MarketSlotConfig : IConfigMarketSlot, ISerializationCallbackReceiver` | `resourceType`, `price`, `_obscuredResourceType`, `_obscuredPrice` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/MissionConditionConfig.cs` | `MissionConditionConfig : IConfigMissionCondition` | `key`, `condition`, `value`, `stringValue` | `SetValue`, `GetValue` |
| `BlackDeck.Config/BlackDeck/Config/MissionConfig.cs` | `MissionConfig : BaseConfig, IConfigMission` | `id`, `index`, `title`, `icon`, `tier`, `go`, `eventsId`, `missionType`, `trigger`, `conditions`, `rank`, `group`, `countable`, `blockerMissionIndex`, `targetValue`, `loot` | `IsMatch`, `CheckCondition` |
| `BlackDeck.Config/BlackDeck/Config/MissionConfigRaw.cs` | `MissionConfigRaw : MissionConfig, ISerializationCallbackReceiver` | `type`, `triggerType`, `triggerConditions` | — |
| `BlackDeck.Config/BlackDeck/Config/MissionsConfigs.cs` | `MissionsConfigs : BaseConfig, IConfigMissions, IAutoConfigurable` | `missions`, `missionsIdCache`, `missionsIndexCache` | `GetMissionPrevious`, `GetMissions`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ModuleConfig.cs` | `ModuleConfig : MonoBehaviour, IConfig, IModule` | `_logger`, `_globalConfig`, `_isLoadFunc`, `m_OnInitialized`, `ResourceOrderList`, `_resourceOrderDictionary`, `_cardUnitsOrderDictionary`, `_cardHeroesOrderDictionary`, `_equipmentSetsOrderDictionary`, `_lootPackagesOrderDictionary` | `GetConfigGuildWar`, `Initialize`, `Initialize`, `ParseGlobalConfig`, `Awake`, `InitRewardOrders`, `CalculateRewardOrder` |
| `BlackDeck.Config/BlackDeck/Config/ModuleConfigCards.cs` | `ModuleConfigCards : IModuleConfigCards` | `_configGlobal`, `_simpleCardInfoTag`, `_hideUiTag`, `_cardsById`, `_cardsByLowerId`, `_bossesById`, `_heroesById`, `_unitsById`, `_campaignSpecialUnitsById`, `_towerSpecialUnitsId`, `_transformationsById`, `_godsById`, `_altarsById`, `_configCards` | `SetCards`, `AddCardData`, `GetCardData`, `GetCardDataByLowerId`, `GetTowerSpecialUnitCardData`, `GetTransformationCardData`, `IsShowSpecialCardInfo`, `IsHideUI`, `GetCardDataByListDictionary` |
| `BlackDeck.Config/BlackDeck/Config/ModuleConfigCreator.cs` | `ModuleConfigCreator : IModuleConfigCreator` | — | `TowerCardID`, `AbilitiesTargetTags` |
| `BlackDeck.Config/BlackDeck/Config/NaturalComparer.cs` | `NaturalComparer : Comparer<string>` | `table` | `Compare`, `PartCompare` |
| `BlackDeck.Config/BlackDeck/Config/OfferConfig.cs` | `OfferConfig : IOfferConfig, IShopItemConfig, ISerializationCallbackReceiver` | `id`, `suffix`, `localization`, `type`, `displayArea`, `priority`, `triggerBy`, `segment`, `weight`, `inStock`, `priceType`, `productId`, `resourcePrice`, `discountValue`, `durationMode`, `duration`, `startTime`, `endTime`, `cooldownGroup`, `cooldown`, `showPopup`, `menuIconBack`, `menuIcon`, `menuGodFragment`, `image`, `headerImage`, `color1`, `color2`, `format`, `offerGroup`, `headOffer`, `offerPosition`, `_resourceType`, `items`, `_obscuredWeight`, `_obscuredResourcePrice`, `_obscuredDiscountValue` | `Clone`, `OverrideDynamicData`, `CombineId`, `AfterParse`, `Validate`, `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/OfferDynamicDataConfig.cs` | `OfferDynamicDataConfig` | `id`, `instance`, `priority`, `startTime`, `endTime` | — |
| `BlackDeck.Config/BlackDeck/Config/OffersDataConfig.cs` | `OffersDataConfig : BaseConfig, IConfigOffersData, IAutoConfigurable, ISerializationCallbackReceiver` | `popUpShowCooldownMinutes`, `xpBoostPopupShowCooldownMinutes`, `showFirstPopUps`, `showSecondPopUps`, `showAfterPopUps`, `showMainMenuOffers`, `showGuildLobbyOffers`, `offersItemsConfigs`, `offerDynamicDataConfigs`, `_configsByID`, `_configsByProductID`, `_eventOffers` | `IsConfig`, `IsConfigFromTriggerId`, `GetConfig`, `GetConfigByProductId`, `GetEventOffers`, `GetOfferIdByProductId`, `Initialize`, `OnBeforeSerialize`, `OnAfterDeserialize`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/PVPConfig.cs` | `PVPConfig : BaseConfig, IConfigPVP, IAutoConfigurable` | `minPowerMultiplier`, `maxPowerMultiplier`, `lowerShiftLimit`, `upperShiftLimit`, `enemyIdsBufferCount`, `ratingBottomLine`, `leaguePoints`, `startCups`, `refreshCost`, `leagues`, `arenaLeagueDps`, `durationRanking`, `separateRanking`, `separateRankingSeconds`, `refreshHistoryCount`, `leagueLastCount`, `maxLogsCount`, `dailyLossesCount`, `generateBotBasePower`, `generateBotTransitionValue`, `firstMult`, `secondMult`, `arenaRankingUpdateHours`, `enemiesRefreshDelay`, `matchmakingStart`, `matchmakingCount`, `leaguesLevel`, `leaguesRating`, `leaguesPower`, `userNames`, `fakeCardRarities`, `fakeSets`, `fakeLevelRandomFactor`, `fakeEquipmentLevelValue`, `fakeEquipmentLevelFactor`, `fakeEquipmentRarityFactor`, `fakeEquipmentRankFactor`, `leaguesLoot` | `GetLeague`, `GetArenaSeasonChest`, `GetLeague`, `GetServerJson`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/PVPFakeCardRarities.cs` | `PVPFakeCardRarities : IPVPFakeCardRarities` | `deckPower`, `rarities` | — |
| `BlackDeck.Config/BlackDeck/Config/PVPFakeCardRarity.cs` | `PVPFakeCardRarity : IPVPFakeCardRarity` | `rarity`, `weight` | — |
| `BlackDeck.Config/BlackDeck/Config/PassiveIncomeBuilding.cs` | `PassiveIncomeBuilding : IPassiveIncomeBuilding` | `type`, `slotCount` | — |
| `BlackDeck.Config/BlackDeck/Config/PassiveIncomeBuildingsConfig.cs` | `PassiveIncomeBuildingsConfig : BaseConfig, IAutoConfigurable, IPassiveIncomeBuildingsConfig` | `passiveIncomeBuildings`, `gemMineLevels`, `sparringPitLevels`, `isGemMineDisabled` | `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/ProdConfigMailLauncher.cs` | `ProdConfigMailLauncher : BaseConfig` | `MailConfig`, `Versions` | `IsMailConfigValid` |
| `BlackDeck.Config/BlackDeck/Config/PropertyLocalizationKey.cs` | `PropertyLocalizationKey : IPropertyLocalizationKey` | `property`, `key`, `leftValue`, `rightValue` | — |
| `BlackDeck.Config/BlackDeck/Config/RandomMultiplier.cs` | `RandomMultiplier : IConfigRandomMultiplier` | `attributeType`, `min`, `max` | — |
| `BlackDeck.Config/BlackDeck/Config/RankData.cs` | `RankData` | `Name`, `Rank`, `Strength`, `Attack`, `Passive1` | — |
| `BlackDeck.Config/BlackDeck/Config/RankLock.cs` | `RankLock : IRankLock` | `lockFeature`, `rank`, `stage`, `visibleRank`, `visibleStage`, `isShowWindow`, `isShowAtRankUpWindow`, `isCheckBanned`, `image`, `label`, `description`, `popUpTag` | — |
| `BlackDeck.Config/BlackDeck/Config/RankLocksConfig.cs` | `RankLocksConfig : BaseConfig, IConfigRankLocks` | `locks`, `newbieUnclockDate`, `isDeepLinkingEnabled` | `Get` |
| `BlackDeck.Config/BlackDeck/Config/ResourceDropValue.cs` | `ResourceDropValue : IResourceDropValue, ISerializationCallbackReceiver` | `resourceType`, `value`, `_obscuredResourceType`, `_obscuredValue` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/Config/SegmentAction.cs` | `SegmentAction : ISegmentAction` | `actionType`, `modifierID`, `offerName`, `weightModifier`, `delay`, `triggerID`, `statistic`, `statisitcValue`, `offerGroup` | — |
| `BlackDeck.Config/BlackDeck/Config/SerializableDateTimeUtcConverter.cs` | `SerializableDateTimeUtcConverter : JsonConverter<SerializableDateTimeUtc>` | — | `WriteJson`, `ReadJson` |
| `BlackDeck.Config/BlackDeck/Config/ShopPackConfig.cs` | `ShopPackConfig : IConfigShopPack, IShopItemConfig, ISerializationCallbackReceiver` | `id`, `tab`, `category`, `openRank`, `stockLimitType`, `stock`, `cooldown`, `productId`, `resourceType`, `softCurrency`, `price`, `tag`, `profit`, `lootPackageId`, `conditions`, `conditionsRaw`, `discount`, `tagSprite`, `itemGroupRaw`, `gameItemGroup`, `_obscuredStockLimitType`, `_obscuredStock`, `_obscuredCooldown`, `_obscuredPrice`, `_obscuredResourceType` | `OnBeforeSerialize`, `OnAfterDeserialize`, `SetTag` |
| `BlackDeck.Config/BlackDeck/Config/SmartFormatChecker.cs` | `SmartFormatChecker` | — | `Analyze`, `Parse`, `FindTags`, `ValidateTagClosed`, `AddError`, `SetCompare`, `CompareToEnglish`, `PrintErrors`, `ParseSmart` |
| `BlackDeck.Config/BlackDeck/Config/SparringPitLevel.cs` | `SparringPitLevel : ISparringPitLevel` | `upgradePrice`, `rank1`, `rank2`, `rank3`, `rank4`, `rank5`, `rank6` | `GetSpeedByRank`, `GetRegenTime` |
| `BlackDeck.Config/BlackDeck/Config/StageConfigMailLauncher.cs` | `StageConfigMailLauncher : BaseConfig` | `MailConfig`, `Versions` | `IsMailConfigValid` |
| `BlackDeck.Config/BlackDeck/Config/SummonCardsRaw.cs` | `SummonCardsRaw` | `rarity`, `cards` | — |
| `BlackDeck.Config/BlackDeck/Config/SummonConfig.cs` | `SummonConfig : BaseConfig, IConfigSummon, IAutoConfigurable` | `summonPanelConfigs`, `summoningPanels`, `summonEvents`, `_is3DChip`, `_canPurchaseChipsViaGems` | `InitSummonPanelConfigs`, `GetSummonEvent`, `GetGuaranteedSummonRarity`, `GetCards`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/SummonConfigEditorUtils.cs` | `SummonConfigEditorUtils` | — | `GetAllCardConfigs`, `UpdateSummonConfig`, `EDITOR_UpdatePanels` |
| `BlackDeck.Config/BlackDeck/Config/SummonConfigRaw.cs` | `SummonConfigRaw : SummonConfig, ISerializationCallbackReceiver` | `HERO`, `REGULAR`, `ELITE`, `PREMIUM`, `summonProbabilityRegular`, `summonProbabilityElite`, `summonProbabilityHero`, `summonProbabilityPremium`, `summonCardsRegular`, `summonCardsElite`, `summonCardsHero`, `summonCardsPremium`, `summonPrice` | `OnBeforeSerialize`, `OnAfterDeserialize`, `CreteSummonPanels`, `CreteSummonPanel`, `GetSummonRarityType` |
| `BlackDeck.Config/BlackDeck/Config/SummonPriceRaw.cs` | `SummonPriceRaw` | `isPriceGem`, `regularPrice`, `elitePrice`, `heroPrice`, `premiumPrice` | — |
| `BlackDeck.Config/BlackDeck/Config/SummonProbabilityRaw.cs` | `SummonProbabilityRaw` | `rarity`, `firstCycleMult`, `probability` | — |
| `BlackDeck.Config/BlackDeck/Config/TagsConfig.cs` | `TagsConfig : BaseConfig, IConfigTags` | `cardTags` | — |
| `BlackDeck.Config/BlackDeck/Config/TextInputValidatorData.cs` | `TextInputValidatorData` | `inputTypes`, `specialChars`, `isSpaceAllow` | — |
| `BlackDeck.Config/BlackDeck/Config/TowerCardID.cs` | `TowerCardID : ITowerCardID` | — | `SetLevel`, `SetCagedLevel` |
| `BlackDeck.Config/BlackDeck/Config/TownHallCardClassConfig.cs` | `TownHallCardClassConfig : IConfigTownHallCardClass, ISerializationCallbackReceiver` | `classStrengthBonus`, `classPointsPrice`, `_classStrengthBonus`, `_classPointsPrice` | `OnBeforeSerialize`, `OnAfterDeserialize`, `IsValid` |
| `BlackDeck.Config/BlackDeck/Config/TownHallConfig.cs` | `TownHallConfig : BaseConfig, IConfigTownHall, IAutoConfigurable` | `townHallConfigs`, `townHallCardClassConfigs`, `townHallCardLevelCapConfigs`, `townHallCardLevelsCapInfoConfig`, `cardClassUpgradeResourceType`, `cardLevelCapUpgradeResourceType`, `isCardClassLocked`, `isCardLevelCapLocked`, `isCardTraitLocked` | `GetFactionConfigByLevel`, `GetCardLevelCapConfigByLevel`, `GetCardLevelUpgradeCount`, `GetCardClassConfigByLevel`, `UpdateConfig` |
| `BlackDeck.Config/BlackDeck/Config/TownHallFactionConfig.cs` | `TownHallFactionConfig : IConfigTownHallFaction, ISerializationCallbackReceiver` | `strength`, `cost`, `resourceType`, `_obscuredStrength`, `_obscuredCost`, `_obscuredResourceType` | `OnBeforeSerialize`, `OnAfterDeserialize`, `IsValid` |
| `BlackDeck.Config/BlackDeck/Config/Tribe.cs` | `Tribe : ITribe` | `_configTribe` | — |
| `BlackDeck.Config/BlackDeck/Config/UnitsBucket.cs` | `UnitsBucket : IUnitsBucket` | `bucketShift`, `cardId` | — |
| `BlackDeck.Config/BlackDeck/Config/VersionConfig.cs` | `VersionConfig : IVersionConfig` | `_appVersion`, `_configVersion` | — |
| `BlackDeck.Config/BlackDeck/Config/Weight.cs` | `Weight : IWeight` | `type`, `weight` | — |
| `BlackDeck.Config/BlackDeck/ConfigSubscription.cs` | `ConfigSubscription : IConfigSubscription, ISerializationCallbackReceiver` | `id`, `priority`, `icon`, `purchaseOption1`, `purchaseOption2`, `isInstantBattles`, `isExclusiveAvatar`, `skipTicketsPerDay`, `adTicketsPerDay`, `freeChipFactor`, `coinsBoost`, `xpBoost`, `guildCoinBoost`, `fragmentRequestsBoost`, `staminaRegenerationBoost`, `isPremiumLabel`, `_obscuredSkipTicketsPerDay`, `_obscuredAdTicketsPerDay`, `_obscuredFreeChipFactor`, `_obscuredCoinsBoost`, `_obscuredXpBoost`, `_obscuredGuildCoinBoost`, `_obscuredFragmentRequestsBoost`, `_obscuredStaminaRegenerationBoost` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/DataPlayerRank.cs` | `DataPlayerRank : IDataPlayerRank, ISerializationCallbackReceiver` | `stamina`, `staminaRefill`, `exp`, `expSum`, `unitSlots`, `heroSlots`, `progressReward`, `rewards`, `_obscuredStamina`, `_obscuredStaminaRefill`, `_obscuredExp`, `_obscuredExpSum`, `_obscuredUnitSlots`, `_obscuredHeroSlots` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `BlackDeck.Config/BlackDeck/SeasonCardSchedule.cs` | `SeasonCardSchedule : ISeasonCardSchedule` | `cardIdToWeeksMap` | `GetClosestWeekForCard` |
| `BlackDeck.Config/JsonSplitter.cs` | `JsonSplitter` | `_idFields`, `_outputDir`, `_inputDir` | `SplitJson`, `TryGetId`, `SwitchRef`, `GetJsonMap`, `GetReferenceCount`, `FindObjectsWithId`, `PreserveExternalRefs`, `GetAllRefs`, `CollectRefs`, `FormatRef` |
| `BlackDeck.Config/MapGeneration.cs` | `MapGeneration : MonoBehaviour` | — | — |
| `BlackDeck.Config/Properties/AssemblyInfo.cs` | `not detected` | — | — |
| `BlackDeck.Config/UnitySourceGeneratedAssemblyMonoScriptTypes_v1.cs` | `UnitySourceGeneratedAssemblyMonoScriptTypes_v1` | — | `Get` |

## Interface declarations

Paths are relative to `unity-scripts/BlackDeck/BlackDeck/`. The following is extracted source text (attributes and using lines omitted), preserving signatures, names and nested enums. Interfaces provide no implementation. Full file paths are indexed separately.

### `IFeatureCardLevelUp.cs`

```csharp
public interface IFeatureCardLevelUp : IFeature
{
	event Action<IDataEventCardLevelUp> OnCardLevelUp;

	UniTask CardLevelUp(IDeckCard targetCard, IReadOnlyList<ICardBase> sacrificeCards);

	List<ICardBase> GetAllSacrificeCards(IDeckCard upgradeCard);

	int GetExpFromSacrificeCard(IDeckCard upgradeCard, ICardBase sacrificeCard);

	int GetLevelUpPrice(IDeckCard card, IReadOnlyList<ICardBase> sacrificeCards);

	bool CheckLevelUpPrice(IDeckCard card, IReadOnlyList<ICardBase> sacrificeCards);

	ICardLevelProgress GetCardLevelProgress(int totalExp, IDeckCard card);

	ICardLevelProgress GetCardLevelProgress(IDeckCard card, int craftedExp);

	int GetCardTotalExp(IDeckCard card);

	int GetExpForLevel(int level, IDeckCard card);

	int GetExpForLevel(int level, int rank);
}
```

### `IFeatureCardEvolve.cs`

```csharp
public interface IFeatureCardEvolve : IFeature
{
	event Action<IDataEventCardEvolve> OnCardEvolve;

	UniTask CardEvolve(IDeckCard targetCard, IReadOnlyList<ICardBase> sacrificeCards);

	bool IsCardReadyToEvolve(IDeckCard card);

	List<ICardBase> GetAllSacrificeCards(IDeckCard card);

	int GetSacrificeCountForEvolve(IDeckCard card);

	int GetEvolvePrice(IDeckCard card);

	bool CheckEvolvePrice(IDeckCard card);
}
```

### `IFeatureCardAscension.cs`

```csharp
public interface IFeatureCardAscension : IFeature
{
	event Action<IDataEventCardAscension> OnCardAscension;

	event Action<ConfigEnums.ResourceType, int> OnMixSouls;

	UniTask CardAscension(IDeckCard targetCard);

	IReadOnlyList<IResourcePrice> GetAscensionPrice(IDeckCard card);

	bool CheckAscensionPrice(IDeckCard card);

	IReadOnlyList<IResourceItem> GetAllAscensionResourceTypes();

	bool TryGetSoulPrevTier(ConfigEnums.ResourceType soul, out ConfigEnums.ResourceType outValue);

	bool TryGetSoulNextTier(ConfigEnums.ResourceType soul, out ConfigEnums.ResourceType outValue);

	int GetSoulMixPrice(ConfigEnums.ResourceType targetSoul, int amount);

	bool CheckSoulMixResources(ConfigEnums.ResourceType targetSoul, int amount);

	UniTask MixSouls(ConfigEnums.ResourceType targetSoul, int amount);
}
```

### `IFeatureCardAbilityUpgrade.cs`

```csharp
public interface IFeatureCardAbilityUpgrade : IFeature
{
	event Action<IDataEventCardAbilityUpgraded> OnCardAbilityUpgraded;

	UniTask CardAbilityUpgrade(IDeckCard targetCard, IReadOnlyList<ICardBase> sacrificeCards);

	List<ICardBase> GetAllSacrificeCards(IDeckCard card);

	bool IsNotification(IDeckCard card);

	int GetCardAbilityUpgradeCountAvailable(IDeckCard card);

	int GetCardAbilityUpgradeCountAvailableForSlot(ConfigEnums.AbilitySlot slot, IDeckCard card);

	int GetAbilityUpgradePrice(IDeckCard card, int sacrificeCount);

	bool CheckAbilityUpgradePrice(IDeckCard card, int sacrificeCount);
}
```

### `IFeatureCardCollection.cs`

```csharp
public interface IFeatureCardCollection : IFeature
{
	IReadOnlyList<IDeckCard> Cards { get; }

	int UnitsPoolCount { get; }

	int HeroesPoolCount { get; }

	int MaxUnitsPoolAmount { get; }

	int MaxHeroesPoolAmount { get; }

	bool IsUnitsMaxPool { get; }

	bool IsHeroesMaxPool { get; }

	event Action<IDeckCard, bool> OnCardChanged;

	event Action OnCardsChanged;

	event Action<string> OnCardDestroyed;

	IDeckCard CreateDeckCard(IDataModelCard dataDeckCard, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Ally, IDataModelArenaPlayer arenaPlayer = null, bool isDead = false);

	IDeckCard CreateDeckCard(string name, int rank = 1, int level = 1, int exp = 0, int ascension = 0, IReadOnlyList<int> abilityLevels = null, IReadOnlyList<IDataModelEquipment> equipments = null, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Enemy, bool inCage = false, int foilLevel = 0, bool isSupportFoil = true, IDataModelArenaPlayer arenaPlayer = null, string cardId = "", int traitLevel = 0, string? skinId = null);

	IDeckCard CreateDeckCard(IDeckCard inCard);

	IDeckCard CreateDeckCard(IStageCardsConfig inCard);

	IDeckCard CreateDeckCardGuildBoss(IStageCardsConfig inCard, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Enemy);

	IDeckCard CreateDeckCardGods(string name, bool isNotCollected, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Ally);

	IDeckCard CreateMaxDeckCardGods(string name, bool isNotCollected);

	IDeckCard CreateDeckCardGods(IDeckCard inCard, bool isNotCollected);

	IDeckCard CreateDeckCardGods(IDataModelCard dataDeckCard, bool isNotCollected, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Ally, IDataModelArenaPlayer arenaPlayer = null);

	IReadOnlyList<IDeckCard> CreateDeckCards(IReadOnlyList<IDataModelCard> dataDeckCards, IReadOnlyList<string> deadCards, IDataModelArenaPlayer arenaPlayer = null);

	IReadOnlyList<IDeckCard> CreateDeckCards(IReadOnlyList<IDataModelCard> dataDeckCards, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Enemy, IDataModelArenaPlayer arenaPlayer = null);

	IReadOnlyList<IDeckCard> CreateDeckCardsGods(IReadOnlyList<IDataModelCard> dataDeckCards, bool isNotCollected, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Enemy, IDataModelArenaPlayer arenaPlayer = null);

	IDeckCard GetCard(string cardId);

	List<IDeckCard> GetCards(IEnumerable<string> cardIds);

	List<IDeckCard> GetCards(Predicate<IDeckCard> predicate);

	string GetCardLocalizedDescription(IDeckCard card);

	string GetCardLocalizedStory(IDeckCard card);

	string GetCardLocalizedName(IDeckCard card);

	void RemoveNewCardsBadge(IReadOnlyList<IDeckCard> cards = null);

	UniTask UnEquipCardAll(string cardId, ConfigEnums.DeckType deckType, Action onComplete, CancellationToken token);

	string GetListDeckWithCard(string cardId);

	IReadOnlyList<string> GetDeckIds(string cardId);

	bool IsCardInAllDeck(string cardId);

	bool IsCardInSimpleDeck(string cardId);

	bool IsCardInGuildWarDefendDeck(string cardId, bool isCheckFrozen);

	bool IsCardInDeck(string cardId, ConfigEnums.DeckType deckType);

	bool IsUniqueCardInCollection(IDeckCard card, IReadOnlyList<IDeckCard> excludeCards);

	IDeckCard GetCardForCraftExp(IDeckCard targetCard, ICardLevelProgress cardLevelProgress);

	IDeckCard GetCardNextEvolve(IDeckCard targetCard);

	IDeckCard GetCardNextAscension(IDeckCard targetCard);

	IDeckCard GetCardNextEquipmentLevel(IDeckCard targetCard, IDataModelEquipment equipment);

	IDeckCard GetFoilCard(IDeckCard targetCard, int foilLevel);

	IDeckCard GetLevelCapCard(IDeckCard targetCard);

	IDeckCard GetMaxDeckCard(IDeckCard targetCard, int foilLevel);

	IDeckCard GetGodNextLevelUp(IDeckCard targetCard);

	IDeckCard GetGodNextRank(IDeckCard targetCard);

	IDeckCard GetCardWithFakeTraitLevel(IDeckCard targetCard, int traitLevel);

	IDeckCard GetFakeCard(IDataModelCard card, int traitLevel, string cardSkinId, int cardSkinLevel, bool isSkinSelected);

	UniTask SetFavoriteCard(string cardId, CancellationToken token);

	CardDisabledState GetDisableState(IDeckCard deckCard, bool isDisabled);

	IExpCard GetResourceCard(ConfigEnums.ResourceType resourceType, int amount);
}
```

### `IFeatureDecks.cs`

```csharp
public interface IFeatureDecks : IFeature
{
	int DeckCapacity { get; }

	int UnitsPoolCount { get; }

	int HeroesPoolCount { get; }

	IReadOnlyList<IDeckCard> TargetDeckCards { get; set; }

	string TargetDeckSId { get; set; }

	string TargetDeckUniqId { get; set; }

	event Action<string> OnDeckChanged;

	int GetDeckCount(ConfigEnums.DeckType deckType);

	UniTask ChangeDefenceDeck(int tab, CancellationToken token);

	UniTask ChangeSelectedDeck(int tab, ConfigEnums.DeckType deckType, CancellationToken token);

	UniTask CopyDeck(string sourceDeckId, string targetDeckId, CancellationToken token);

	UniTask CopyGuildWarAttackDeck(CancellationToken token);

	string DeckIdByNumber(int number, ConfigEnums.DeckType deckType = ConfigEnums.DeckType.SimpleDeck);

	int DeckNumberByID(string deckId);

	ConfigEnums.DeckType DeckTypeByID(string deckId);

	string GetDeckNameShort(string deckId, bool isSingleDeck = false);

	string GetDeckName(string deckId, bool isSingleDeck = false);

	string GetFrozenDeckName(string deckId, bool isSingleDeck = false);

	string GetDeckDescriptionKey(string deckId, ConfigEnums.DeckType deckType);

	IReadOnlyList<IDeckCard> GetDeckCards(string deckId, IReadOnlyList<string> availableCardTag = null);

	IDeckCard GetDeckLeaderCard(string deckId, IReadOnlyList<string> availableCardTag = null);

	bool IsAnyCardFoil(string deckId);

	bool IsAnyCardFoil(IReadOnlyList<IDeckCard> cards);

	BigNumber GetDeckPower(string deckId);

	BigNumber GetDeckPower(IReadOnlyList<IDeckCard> cards);

	UniTask EquipUnEquipCard(string deckSid, bool isActive, Dictionary<DeckCardEquipUnEquip, List<string>> changedCardIds, string leaderId, List<string> allUnitCardIds, CancellationToken token);

	bool IsDeckContainsCard(string deckSid, IDeckCard card);

	bool IsDeckContains(string deckSid, IDeckCard card);

	bool IsAnyDeckContains(IDeckCard card);

	int GetFreeUnitsSlots();

	int GetFreeHeroSlots();

	void SetDecks(IReadOnlyList<NetworkPlayerDeck> validationDataDecks);
}
```

### `IFeatureResources.cs`

```csharp
public interface IFeatureResources : IFeature
{
	event Action OnResourcesChanged;

	event Action OnResourceChanged;

	int GetResourceMaxValue(int rank, ConfigEnums.ResourceType resourceType);

	int GetResourceRegenTime(ConfigEnums.ResourceType resourceType);

	int GetResourceCount(ConfigEnums.ResourceType resourceType);

	int GetResourceCount(string currency);

	int GetResourceMaxValue(ConfigEnums.ResourceType resourceType);

	bool HasResource(ConfigEnums.ResourceType resourceType, int count);

	bool HasResource(string currency, int count);

	void UseResources(IReadOnlyCollection<IDataModelItem> items);

	string GetPriceString(string currency, int priceAmount);

	string GetPriceString(IReadOnlyDictionary<ConfigEnums.ResourceType, int> price);
}
```

### `IFeatureCampaign.cs`

```csharp
public interface IFeatureCampaign : IFeature
{
	int LastCampaignEpisodeEntered { get; set; }

	int LastCampaignLevelEntered { get; set; }

	int CollectedStarsAmount { get; }

	int CurrentLevel { get; set; }

	int CurrentEpisode { get; set; }

	int CurrentDifficulty { get; }

	bool NewEpisodeUnlocked { get; set; }

	int MaxReachedLevelZeroBase { get; }

	int LevelProgressCount { get; }

	int StarsByCards(int aliveCards, IConfigCampaignStage stageData);

	int CountAliveCards(IReadOnlyList<IBattleCard> cards);

	int GetLastLevelInChapter(int chapter);

	bool IsChapterComplete(int chapterNum, ConfigEnums.Difficult diff);

	int GetLevelStatus(int episodeNum, int levelNum);

	int GetLevelStarts(int levelNum);

	int GetLevelWins(int levelNum, int difficult);

	int EpisodeAndLevelToNum(int episodeNum, int levelNum);

	int GetWins(int level, int episode, int difficult);

	(int, int) GetLevelInfo(int level);

	void LevelsProgressUpdate();

	void ClearChaptersMigrate();

	void LevelNumToEpisodeAndLevel(int level, ref int episodeNum, ref int levelNum, ref int lastLevelInEpisode);

	int CalcMaxLevelForDiff(int diff);
}
```

### `IFeatureDungeons.cs`

```csharp
public interface IFeatureDungeons : IFeature
{
	bool IsDungeonFactionsLocked { get; }

	DateTime GetFactionsDungeonShopRefreshTime();

	int GetChapterIndex(IConfigDungeonChapter chapter);

	IConfigDungeonChapter GetChapter(int index);

	IReadOnlyList<IConfigDungeonChapter> GetChaptersAll();

	IReadOnlyList<IConfigDungeonChapter> GetChaptersForMap();

	IConfigDungeonChapter GetChapterFactionsAll();

	IReadOnlyList<IConfigDungeonChapter> GetChapterFactions();

	bool IsDungeonOwnDeck(IConfigDungeonChapter? chapter);

	string GetDungeonDeckId(IConfigDungeonChapter chapter);

	List<string> GetDungeonAllDecks();

	void OpenDungeonNoEnergyPopUp(IConfigDungeonChapter chapter);

	void OpenFactionDungeonsRulesPopUp();

	void OpenDungeonHubWindow();

	void OpenFactionDungeonShop();

	void ShowLockedDungeonInfo(RectTransform rect);

	bool IsAlert(bool isAllFactions);

	void DisableAlert(bool isAllFactions);
}
```

### `IFeatureTower.cs`

```csharp
public interface IFeatureTower : IFeature
{
	int TowerStartProgress { get; }

	int CurrentTowerFloor { get; }

	int TowerMaxFloor { get; }

	int TowerMaxProgress { get; }

	int StartTowerFloor { get; set; }

	int StartTowerKills { get; }

	int CurrentTowerProgress { get; }

	int StartTowerMax { get; }

	int StartCheckPoint { get; }

	bool IsCanPlay { get; }

	int LastTowerProgress { get; }

	int LastKills { get; }

	bool RewardWindowShown { get; }

	UniTask InitializeFields(CancellationToken token);

	int ProgressToTowerFloor(int inProgress);

	int TowerFloorToProgress(int floor);

	void OnTowerLevelWillStart(int towerFloor);

	void AddTowerEnemyKill();

	List<ITowerCardID> CardIdsOnCheckpoint(int checkPointID, bool canGenerateBoss = true);

	IEventTowerCheckPoint GetCheckPoint(int num);

	int GetCardCategory(string inId);

	IEventTowerFloor GetEventTowerFloor(int num);

	int GetCardTowerLevel(int checkPointId, int floorNum, string cardId);

	void SetGeneratedReward(IDataModelTowerLoot inRewards);

	void SetupNewTowerEvent();

	void SetStartEnemyDeck(IEnumerable<IBattleCard> inDeck);

	List<IDeckCard> GetTowerDeckCards(bool generateNew);

	void OnCardDestroyed(IBattleCard card, CancellationToken token);

	void OnEnemyCardAddedOnField(ref IBattleCard card);

	TowerFinishBattleRequest CreateFinishRequest(int checkPoint);

	TowerCheckpointClearedRequest CreateCheckpointClearedRequest(int checkPoint);

	List<IDataModelItem> GetChestFinalReward();

	UniTask ShowConnectedLootPopUp(CancellationToken token);

	IReadOnlyList<IDataModelItem> GetAllLoot();

	void OnCloseRewardWindow();
}
```

### `IFeatureArena.cs`

```csharp
public interface IFeatureArena : IFeature
{
	public enum InitStatus
	{
		None = 0,
		Fail = 1,
		InProgress = 2,
		Done = 3
	}

	InitStatus InitializeStatus { get; }

	bool IsPresetBattlesCompleted { get; }

	IDataModelArenaPlayer Player { get; }

	IDataModelArenaPlayer EnemySelected { get; }

	bool IsPaidRefresh { get; }

	DataTypes.Leagues NewLeague { get; set; }

	int NewDefenceLogCount { get; }

	event Action<bool> OnArenaChanged;

	UniTask<IBaseWindow> ShowArenaWindow(int beginTab = 0);

	IReadOnlyList<IDataModelArenaPlayer> GetEnemies(Func<IDataModelArenaPlayer, bool> predicate = null);

	IReadOnlyList<IDataModelArenaPlayer> GetLeaderboards(Func<IDataModelArenaPlayer, bool> predicate = null);

	bool EqualsLeaderboards(IReadOnlyList<IDataModelArenaPlayer> leaderboards1, IReadOnlyList<IDataModelArenaPlayer> leaderboards2);

	NetworkGuildInfo GetGuildInfo(string playerId);

	IReadOnlyList<IDataModelArenaLog> GetLogs(Func<IDataModelArenaLog, bool> predicate = null);

	DateTime GetTimeRanking();

	UniTask<bool> Initialize(CancellationToken token);

	UniTask<bool> RequestCheckArenaDefense(CancellationToken token);

	UniTask<bool> RefreshArena(bool autoRefresh, bool refreshEnemies, DataRequestArenaBattleComplete requestArenaBattle, string refreshType, CancellationToken token);

	UniTask<bool> RefreshEnemies(CancellationToken cancellationToken);

	UniTask OnBattleBegan(CancellationToken token);

	int GetScore(bool isWin, int playerRating, int enemyRating, DataTypes.Leagues league);

	void OnEnemyPressBattle(IDataModelArenaPlayer arenaPlayer);

	UniTask OnEnemyPressLeaders(IDataModelArenaPlayer arenaPlayer, NetworkGuildInfo guildInfo, CancellationToken token);

	UniTask OnEnemyPressLog(IDataModelArenaPlayer arenaPlayer, bool attackDeck, IDataModelArenaLog log, NetworkGuildInfo guildInfo, CancellationToken token);

	UniTask OnBattleComplete(bool isWin, bool isLeave, bool haveDeadCards, int foilCards, bool isEnemyFirst, CancellationToken token);

	int GetUnclaimedLeagueRewardsCount();

	bool IsUnclaimedLeagueRewards();

	bool IsLeagueRewardUnclaimed(DataTypes.Leagues league);

	UniTask<LeagueReward> ClaimLeagueReward(DataTypes.Leagues league, bool isAutoClaim, CancellationToken token);

	bool IsWin(IDataModelArenaPlayer enemy);

	void ArenaRefill();

	IEnumerable<IDataModelMission> GetProgressMissions(DataTypes.Leagues league, bool isProgressLeague);

	bool IsUnclaimedMissionsRewards();

	UniTask<IReadOnlyList<IDataModelItem>> ClaimMissionsRewards(CancellationToken token);

	UniTask ClearNewDefenseLogCount(CancellationToken token);
}
```

### `IFeatureConfigBundleLoader.cs`

```csharp
public interface IFeatureConfigBundleLoader : IFeature
{
	string? StartBundleName { get; }

	string AddressableBundlesUrl { get; }

	string BundlePath { get; }

	bool IsLoadFromCache { get; }

	UniTask OnLoadFromCache(CancellationToken cancellationToken);

	void ClearCache();

	UniTask<bool> OnLoad(BundlesConfig config, int group, CancellationToken cancellationToken);
}
```

### `IFeatureCardsStats.cs`

```csharp
public interface IFeatureCardsStats : IFeature
{
	BigNumber GetDeckPower(IEnumerable<IDeckCard> cards, bool includeTransformation = false);
}
```

### `IGameItemGroup.cs`

```csharp
public interface IGameItemGroup
{
	string GroupID { get; }

	ConfigEnums.LootGroupType GroupType { get; }

	bool IsFragmentSummonGroup { get; }

	IReadOnlyList<IGameItemWeight> Items { get; }

	IEnumerable<IDataLootConfig> GetLootItems(IGameRandom random, int groupRandValue = -1);

	bool IsContainsCardSkin(string cardSkinId);
}
```

### `IDataLootConfig.cs`

```csharp
public interface IDataLootConfig
{
	int Limit { get; }

	ConfigEnums.LootMode Mode { get; }

	string ParameterA { get; }

	int ParameterB { get; }

	int ParameterC { get; }
}
```

### `IConfigEquipmentTable.cs`

```csharp
public interface IConfigEquipmentTable
{
	int GetSellPrice(IDataModelEquipment equipment);

	int GetBuyPrice(IDataModelEquipment equipment);

	int GetPriceLevelUp(IDataModelEquipment equipment);

	int GetRandomWeightsValue(int level, IGameRandom random);

	int GetAttributeLevelByRarity(EquipmentRarity rarity, int number);
}
```

### `IFeaturePossibleLoot.cs`

```csharp
public interface IFeaturePossibleLoot : IFeature
{
	UniTask InitializeLoot(CancellationToken token);

	IReadOnlyList<IDataModelItem> GetCampaignPossibleLoot(int currentEpisode, int currentLevel, int campaignDifficulty);

	IReadOnlyList<IDataModelItem> GetCampaignPossibleLoot(int levelAbsoluteNumber, int campaignDifficulty);

	IReadOnlyList<IDataModelItem> GetCampaignPossibleLoot(int levelAbsoluteNumber, int campaignDifficulty, ConfigEnums.GameItemType itemType);

	IReadOnlyList<IDataModelItem> GetCampaignPossibleLimitedLoot(int currentEpisode, int currentLevel, int campaignDifficulty, int lootReceivedCount);

	IReadOnlyList<IDataModelItem> GetCampaignPossibleUnlimitedLoot(int currentEpisode, int currentLevel, int campaignDifficulty);

	void GetCampaignPossibleLoot(out List<IReadOnlyList<IDataModelItem>> loots, int currentEpisode, int campaignDifficulty);

	IReadOnlyList<IDataModelItem> GetDungeonsPossibleLoot(string dungeonId, int level);

	IReadOnlyList<IDataModelItem> GetDungeonsPossibleLoot(string dungeonId, int level, ConfigEnums.ResourceType resourceFilter);

	IReadOnlyList<IDataModelItem> GetDungeonsPossibleLimitedLoot(string dungeonId, int level, int limit);

	IReadOnlyList<IDataModelItem> GetDungeonsPossibleUnlimitedLoot(string dungeonId, int level);

	IReadOnlyList<IDataModelItem> GetPackagePossibleLoot(ILootPackage lootPackage);

	void GetItemMinMaxRank(IReadOnlyList<IDataModelItem> items, out int equipmentMinRank, out int equipmentMaxRank);

	List<IDataModelEquipment> GetOneItemByRank(IReadOnlyList<IDataModelItem> items);

	void CombineLoot(List<IReadOnlyList<IDataModelItem>> loots, out IReadOnlyList<IDataModelItem> equipments, out int equipmentMinRank, out int equipmentMaxRank, out IReadOnlyList<IDataModelItem> resources);

	void CombineLoot(IReadOnlyList<IDataModelItem> loot, out List<IDataModelItem> ring, out List<IDataModelItem> necklace, out List<IDataModelItem> banner, out List<IDataModelItem> others);
}
```

### `IFeatureEquipmentCollection.cs`

```csharp
public interface IFeatureEquipmentCollection : IFeature
{
	int FreeSlots { get; }

	bool IsFullSlots { get; }

	IReadOnlyCollection<IDataModelEquipment> Equipments { get; }

	event Action<IReadOnlyList<IDataModelEquipment>, IReadOnlyList<IDataModelEquipment>, string, bool, ConfigEnums.EquipUnEquipEquipmentEventSource> OnEquipUnEquipEquipmentChanged;

	event Action OnSellEquipments;

	event Action<IDataModelEquipment> OnRemovedNewBadgeChanged;

	void RemoveNewEquipmentBadge(IDataModelEquipment equipment);

	UniTask EquipUnEquipEquipment(IDataModelEquipment? equipID, IDataModelEquipment? unEquipID, string cardId, bool isDestroy);

	UniTask UndoAutoEquipEquipment(string cardId, ConfigEnums.EquipUnEquipEquipmentEventSource source, CancellationToken token);

	UniTask UndoAutoEquipEquipments(IReadOnlyList<string> cardIds, ConfigEnums.EquipUnEquipEquipmentEventSource source, CancellationToken token);

	void ResetAutoEquipUndo();

	void ResetAutoEquipUndo(string cardId);

	bool CanAutoEquipUndo(string cardId);

	bool CanAutoEquipBest(string cardId, out IReadOnlyList<IDataModelEquipment> autoEquipments);

	bool CanAutoEquipBestInEmptySlots(IReadOnlyList<string> cardIds, out Dictionary<string, IReadOnlyList<IDataModelEquipment>> autoEquipments);

	UniTask AutoEquipEquipment(string cardId, IReadOnlyList<IDataModelEquipment> autoEquipments, ConfigEnums.EquipUnEquipEquipmentEventSource source, CancellationToken token);

	UniTask AutoEquipEquipments(IReadOnlyDictionary<string, IReadOnlyList<IDataModelEquipment>> cardsEquipments, ConfigEnums.EquipUnEquipEquipmentEventSource source, CancellationToken token);

	IReadOnlyList<IConfigSetEquipment> GetAllSetsInfo();

	IReadOnlyList<IConfigSetEquipment> GetAllSetsInCard(IDeckCard card);

	IReadOnlyList<(string, List<IDataModelEquipment>)> GetAllSetsEquipmentsInCard(IDeckCard card);

	IConfigSetEquipment GetSetConfig(string setId);

	bool IsCardSlotUnLocked(IDeckCard card, EquipmentSlot slot);

	IReadOnlyList<IConfigEquipmentLockSlot> GetCardLockedSlots(string cardId);

	IReadOnlyList<IConfigEquipmentLockSlot> GetCardLockedSlots(IDeckCard card);

	UniTask UnEquipAllEquipment(IDeckCard card, CancellationToken token);

	int GetSellPriceEquipment(IDataModelEquipment equipment);

	void SellEquipments(List<IDataModelEquipment> equipments);

	bool IsNotStackSetEffects(IDeckCard card, IDataModelEquipment equipment, out string tag);

	bool IsNotHeroSetEffects(IDeckCard card, string tag);

	string GetAttributeShortName(IDataModelEquipment equipment, IDataModelEquipmentAttribute attribute);

	string GetIconName(IDataModelEquipment dataEquipment);

	string GetSetIconName(IDataModelEquipment dataEquipment);

	Color GetSetColor(IDataModelEquipment dataEquipment);

	string GetSetName(IDataModelEquipment dataEquipment);
}
```

### `IFeatureLevelUpEquipment.cs`

```csharp
public interface IFeatureLevelUpEquipment : IFeature
{
	EUpgradeOption UpgradeOption { get; }

	event Action<IDataLevelUpEquipmentChanged> OnLevelUpEquipmentChanged;

	void LevelUpEquipment(ulong equipmentId, string? cardId, EUpgradeOption upgradeOption);

	float GetMaxPrimaryStatEquipment(int rank, EquipmentSlot slot, EquipmentAttributeType type);

	int GetPriceLevelUpEquipment(IDataModelEquipment equipment);

	float GetMaxPrimaryStatEquipment(IDataModelEquipment equipment);

	bool IsCanLevelUpForCoins(IDataModelEquipment equipment);

	float GetLevelUpEquipmentValue(IDataModelEquipment equipment);

	bool IsEquipementAtMaxLevel(IDataModelEquipment equipment);

	int AttributeLevelUnlock(IDataModelEquipment equipment, int attributeIndex);

	IDataModelEquipment GetEquipmentUpgradeLevel(IDataModelEquipment equipment, int level);

	string GetChanceKey(IDataModelEquipment equipment);
}
```

### `IFeatureRewards.cs`

```csharp
public interface IFeatureRewards : IFeature
{
	int DailyRewardsLineDays { get; }

	int DailyRewardsBlockDays { get; }

	IReadOnlyList<IDataModelRewardDaily> DailyRewards { get; }

	int CurrentDailyRewardDay { get; }

	bool IsAvailableDailyReward { get; }

	IReadOnlyList<IDataModelRewardActivity> ActivityRewards { get; }

	IReadOnlyList<IActivityRewardConfig> ActivityRewardConfigs { get; }

	event Action OnClaimDailyReward;

	event Action OnResetActivityRewards;

	event Action OnActivityRewardReady;

	event Action OnClaimActivityReward;

	event Action OnActivityRewardTimerChanged;

	UniTask<IReadOnlyList<IDataModelItem>> ClaimDailyReward(CancellationToken token);

	DateTime GetActivityRewardsResetTime();

	TimeSpan GetActivityRewardNextTime();

	UniTask<IReadOnlyList<IDataModelItem>> ClaimActivityReward(int index, CancellationToken token);

	UniTask<IReadOnlyList<IDataModelItem>> ClaimActivityRewardNow(int index, CancellationToken token);

	bool IsAvailableActivityReward(int index);

	int GetActivityRewardCount();

	IReadOnlyList<IDataModelItem> MergeRewards(IReadOnlyList<IDataModelItem> rawRewards);

	IReadOnlyList<IDataModelItem> SortRewards(IReadOnlyList<IDataModelItem> rawRewards);

	IReadOnlyList<IDataModelItem> GenerateLoot(IReadOnlyList<IDataLootConfig> configs);

	IReadOnlyList<IDataModelItem> RemoveDisableInterstitialAds(IReadOnlyList<IDataModelItem> rewards);

	IReadOnlyList<IDataModelItem> GetRewardRankUp(int rank);
}
```

### `IFeatureCollection.cs`

```csharp
public interface IFeatureCollection : IModuleInitialize, IModule, IModuleUpdate, IModuleLateUpdate, IModuleOnApplicationPause2, IModuleOnApplicationResume, IModuleDestroy
{
	IReadOnlyList<IFeature> FeaturesList { get; }

	T GetFeature<T>() where T : notnull, IFeature;
}
```

### `IFeatureAutoEquipDeck.cs`

```csharp
public interface IFeatureAutoEquipDeck : IFeature
{
	event Action<string> OnAutoEquipDeck;

	ConfigEnums.AutoEquipState GetAutoEquipState(string deckId, IReadOnlyList<string> availableTags);

	UniTask AutoEquipDeck(string deckId, IReadOnlyList<string> availableTags, CancellationToken token);

	UniTask UndoAutoEquipDeck(string deckId, CancellationToken token);

	void ResetDeck(string deckId);

	void ResetAllDecks();
}
```

### `IFeatureFastSacrifice.cs`

```csharp
public interface IFeatureFastSacrifice : IFeature
{
	IReadOnlyDictionary<string, int> FastSelectedDictionary { get; }

	void ResetFastSelect();

	void RemoveSelected(string key);

	IReadOnlyList<ICardBase> SelectCards(IDeckCard cardToUpgrade, IEnumerable<ICardBase> selected, IEnumerable<ICardBase> cards, IEnumerable<ICardBase> resources, bool isRealSelection = true);
}
```

### `IFeatureFoil.cs`

```csharp
public interface IFeatureFoil : IFeature
{
	bool IsCardSupportFoil(IDeckCard card);

	void OpenFoilCardWindow(IDeckCard deckCard);

	UniTask UpgradeFoil(IDeckCard dataDeckCard, int totalPrice, int nextFoilLevel, bool isMaxUpgrade, CancellationToken token);

	UniTask ResetFoil(IDeckCard dataDeckCard, SourceData source, CancellationToken token);

	(int, int) GetPossibleFoilUpgrades(IDeckCard deckCard, bool isMaxLevelUpgrade);

	int GetFoilPrice(IDeckCard deckCard);

	bool IsUpgradeNotification(IDeckCard deckCard);
}
```

### `IFeatureCardTraits.cs`

```csharp
public interface IFeatureCardTraits : IFeature
{
	event Action<IDataEventCardTraitify> OnCardTraitify;

	List<ICardBase> GetAllSacrificeCards(IDeckCard upgradeCard);

	int GetSacrificeCountForTraitify(IDeckCard card);

	int GetSacrificeCardRankForTraitify(IDeckCard card);

	bool IsSupportTraits(IConfigCard card);

	bool IsCanTraits(IDeckCard card);

	bool IsEnoughResourcesToTrait(IDeckCard card);

	bool CheckTraitLevelUp(IDeckCard card, int sacrificeCount);

	UniTask TraitLevelUp(IDeckCard upgradeCard, IReadOnlyList<ICardBase> sacrifices, CancellationToken token);

	int PriceCoinTraitLevelUp(IDeckCard card);

	int PriceStarDustTraitLevelUp(IDeckCard card);
}
```

### `IFeatureCardClasses.cs`

```csharp
public interface IFeatureCardClasses : IFeature
{
	string GetLocalizedCardClass(ConfigEnums.CardClassType cardClass);

	bool IsCanBuyUpgrade(int level);

	UniTask RequestCardClassUpgrade(SourceData source, ConfigEnums.CardClassType cardClass, CancellationToken token);

	int GetAlertsCount();
}
```

### `IFeatureCardLevelCap.cs`

```csharp
public interface IFeatureCardLevelCap : IFeature
{
	bool IsUnlock { get; }

	int AlertsCount { get; }

	int CurrentMaxCardLevelCap { get; }

	int NextMaxCardLevelCap { get; }

	IConfigTownHallCardLevelCap NextCardLevelCapConfig { get; }

	event Action OnCardLevelCapUpgraded;

	int GetCurrentMaxCardLevel(IDeckCard deckCard);

	(bool, bool) CanUpgradeLevelCap();

	UniTask UpgradeLevelCap(SourceData source, CancellationToken token);

	void FindLevelUpPoints();
}
```

### `IFeatureCardComparison.cs`

```csharp
public interface IFeatureCardComparison : IFeature
{
	ICardComparisonResult CompareCards(IDeckCard firstCard, IDeckCard secondCard);

	ICardAbilityComparisonResult CompareCardAbilities(IConfigAbilityBase firstAbility, IConfigAbilityBase secondAbility);

	IEquipmentComparisonResult CompareEquipments(IDataModelEquipment firstEquipment, IDeckCard firstCard, IDataModelEquipment secondEquipment, IDeckCard secondCard);
}
```

### `IFeatureCardConverter.cs`

```csharp
public interface IFeatureCardConverter : IFeature
{
	event Action<IDataEventCardConvert> OnCardConvert;

	IExpCard GetConverterResourceCard(int amount);

	List<ICardBase> GetAllSacrificeCards();

	ConfigEnums.ResourceType GetConverterResourceType();

	int GetConvertPrice(IReadOnlyList<ICardBase> sacrificeCards);

	int GetConvertAmount(IReadOnlyList<ICardBase> sacrificeCards);

	int GetConvertAmount(ICardBase card);

	bool CheckConvertPrice(IReadOnlyList<ICardBase> sacrificeCards);

	UniTask Convert(IReadOnlyList<ICardBase> sacrifices);

	int GetFoodConverterAlert();

	IReadOnlyList<IConfigConverterItem> GetFoodConverterItems();
}
```

### `IFeatureCardSkins.cs`

```csharp
public interface IFeatureCardSkins : IFeature
{
	event Action? OnCardSkinChanged;

	IConfigCardSkin GetCardSkinConfig(IDataModelItem modelItem);

	void OpenCardSkinsWindow(IDeckCard deckCard);

	void OpenAssignCardSkinPopup(IDeckCard deckCard, IConfigCardSkin cardSkin);

	void OpenCardSkinInfoPopUp(IDeckCard deckCard, IConfigCardSkin cardSkin);

	void OpenCardSkinInfoPopUp(string cardSkinId);

	void OpenFindCardSkinPopUp(IConfigCardSkin cardSkin);

	void OpenCardInfoPopUp(IDeckCard deckCard, CardInfoViewMode infoViewMode, ConfigEnums.CardInfoPage infoPage);

	void OpenCardSkinsInspectPopUp(IDeckCard deckCard, ConfigEnums.CardSkinsInspectMode cardSkinsInspectMode);

	void OpenCardBigIconPopUp(IDeckCard deckCard, bool isHideRewardState, bool isDefaultCardSprite);

	void OpenCardSkinBigIconPopUp(IConfigCardSkin cardSkin);

	void OpenResetCardSkinPopUp(IDeckCard deckCard, IConfigCardSkin cardSkin);

	void OpenCardSkinSacrificePopUp(IDeckCard deckCard, Action callback);

	void OpenCardSkinLevelsInfoPopUp(IDeckCard deckCard, IConfigCardSkin cardSkin, bool isInfoState);

	void ShowLockedSkinTooltip(RectTransform rect);

	void ShowUnassignedSkinTooltip(RectTransform rect);

	void ShowInfoCardSkinsTooltip(IConfigCardSkin configCardSkin, RectTransform rect);

	void ShowInfoCardSkinsTooltip(string cardSkinId, RectTransform rect);

	void SetLocalDontShowSacrificeCardSkins(bool value);

	UniTask SelectCardSkin(IDeckCard deckCard, string skinId, CancellationToken token);

	UniTask SelectDefaultSkin(IDeckCard deckCard, CancellationToken token);

	UniTask AssignCardSkin(IDeckCard deckCard, string skinId, CancellationToken token);

	UniTask<bool> UpgradeCardSkin(IDeckCard deckCard, string skinId, CancellationToken token);

	UniTask<bool> AltUpgradeCardSkin(IDeckCard deckCard, string skinId, CancellationToken token);

	UniTask<bool> ResetCardSkin(IDeckCard deckCard, string skinId, CancellationToken token);

	ConfigEnums.CardSkinState GetCardSkinState(IDeckCard deckCard, string skinId);

	string GetSelectedCardSkinId(IDeckCard deckCard);

	int GetAvailableSkinsCount(string skinId);

	int GetCurrentSkinLevel(IDeckCard deckCard, string skinId);

	List<NetworkPlayerDeckCardSkin> GetAttachedSkins(string cardId);

	int GetAttachedSkinsCount(IDeckCard deckCard);

	IReadOnlyList<IConfigCardSkin> GetAttachedSkinsConfigs(IDeckCard deckCard);

	IReadOnlyDictionary<string, List<NetworkPlayerDeckCardSkin>> GetMaxDeckCardSkins(IDeckCard deckCard);

	bool IsAltSkinUpgradePrice(IDeckCard deckCard, string skinId);

	string GetSkinUpgradePriceString(IDeckCard deckCard, string skinId);

	string GetAltSkinUpgradePriceString(IDeckCard deckCard, string skinId);

	string GetSkinResetPriceString();

	IReadOnlyDictionary<ConfigEnums.ResourceType, int> GetSkinResetResources(IDeckCard deckCard, string skinId);

	IReadOnlyDictionary<ConfigEnums.ResourceType, int> GetSkinsResetResources(IDeckCard deckCard);

	int GetMaxSkinLevel(string cardId, string skinId);

	IConfigCardSkinStatLevel GetSkinStatLevelConfig(string skinId, int level);

	IConfigCardSkin GetCardSkinConfig(string skinId);

	IConfigCardSkin? TryGetCardSkinConfig(string? skinId);

	IReadOnlyList<IConfigCardSkin> GetCardSkinsConfigs(IDeckCard deckCard);

	IConfigCardSkin GetCardSkinConfig(IDeckCard deckCard, string skinId);

	Color GetSkinHangerColor(ConfigEnums.RarityType rarityType);

	Color GetSkinRarityColor(ConfigEnums.RarityType rarityType);

	string GetSkinRarityColorString(ConfigEnums.RarityType rarity);

	string GetSkinLocalizedTitle(string skinId);

	string GetSkinLocalizedName(string skinId);

	string GetCardSkinsLocalizedTitle(IDeckCard deckCard);

	bool IsCardSupportSkins(IDeckCard card);

	bool IsCardSkinsLocked();

	bool IsCardSkinsFeatureLocked();

	string FormatStatValue(float value, ConfigEnums.AbilityStatsType statType);

	bool IsUnAttachedSkins(IDeckCard deckCard);

	int GetAvatarSkinUnlockLevel();
}
```

### `IFeatureFuse.cs`

```csharp
public interface IFeatureFuse : IFeature
{
	event Action<string, int, string> OnSelectedCardChanged;

	IReadOnlyList<IConfigFuseCard> GetAllMainFuses();

	IReadOnlyList<IConfigFuseCard> GetSubFuses(string id);

	void RemoveSelectedCard(List<string> cardIds);

	bool IsFuseReady(string fuseId);

	UniTask Fuse(string fuseId, Action onComplete);

	IReadOnlyList<IConfigCard> GetMainInfo();

	List<IDeckCard> CreateSubCardData(string mainFuseId);

	bool IsLimitedTimeEvent(string mainFuseId);

	bool IsLimitedTimeEvent(IConfigFuseCard fuseConfig);

	TimeSpan GetTimer(string mainFuseId);

	bool IsLimitedEvent(string fuseId);

	int GetLostFuseLimit(string fuseId);

	int GetCountAlertsInFuse();

	void AlertsShowed();

	bool IsPossibleUseCard(IDeckCard card);

	bool IsCardIdSelected(string fuseId, string cardId);

	string GetSelectedCardId(string fuseID, int slotIndex);

	void SelectCard(string fuseId, int slotIndex, string fullCardId);

	FuseCardStatus GetStatus(string fuseId, int slotIndex);

	IDeckCard GetSelectedCard(string fuseId, int slotIndex);

	bool IsCanSelectCard(IDeckCard card, string fuseId, int slotIndex);
}
```

### `IFeatureFragmentSummon.cs`

```csharp
public interface IFeatureFragmentSummon : IFeature
{
	event Action<IConfigCard> OnFragmentSummon;

	IReadOnlyList<IFragmentSummonCardConfig> GetAvailableIdsCardConfigs();

	string GetCardId(string gameItemId);

	IConfigCard GetCardConfig(string gameItemId);

	string GetShardId(string cardId);

	int GetShardCount(string cardId);

	int GetShardPrice(string cardId);

	void Summon(string cardId);

	void Transition(string cardId);

	int GetAlerts();

	bool IsCardLimit(string cardId);

	string GetPriceString(IConfigCard configCard, string format, bool highlightDeficit);
}
```

### `IFeatureSummon.cs`

```csharp
public interface IFeatureSummon : IFeature
{
	bool Is3DChip { get; }

	bool CanPurchaseChipsViaGems { get; }

	event Action<IDataEventSummon> OnSummon;

	IBaseWindow OpenSummonWindow(int tabIndex = 0, string tab = "");

	void Summon(string summonType, int amount, bool isChips = false, bool isRewardAd = false);

	string GetRarityStringColor(ConfigEnums.RarityType rarity);

	IDataSummonPanelConfig GetSummonPanelConfig(string summonType);

	IDataSummonItem GetSummonItem(string summonType, ConfigEnums.SummonRarityType rarity);

	string GetSummonChipCurrency(string summonType);

	int GetChipPrice(string summonType);

	int GetSummonPrice(string summonType);

	int GetSummonPrice10(string summonType);

	int GetSummonPriceCustom(string summonType, int gemCount);

	bool CheckSummonPrice(string summonType, bool isPriceGem, int amount);

	bool CheckSummonPrice10(string summonType);

	bool CheckSummonChipPrice(string summonType, int amount);

	string GetRarityName(ConfigEnums.SummonRarityType rarity);

	IReadOnlyList<IDataSummonCard> GetPossibleCards(string summonType);

	Dictionary<ConfigEnums.SummonRarityType, float> GetSummonDropRates(string summonType);

	IReadOnlyDictionary<ConfigEnums.SummonRarityType, float> GetRawSummonDropRates(string summonType);

	Dictionary<ConfigEnums.SummonRarityType, float> GetMultipliedSummonDropRates(string summonType);

	ConfigEnums.RarityType GetRarityType(ConfigEnums.SummonRarityType summonRarityType);
}
```

### `IFeatureGuildBoss.cs`

```csharp
public interface IFeatureGuildBoss : IFeature
{
	event Action OnGuildBossesStateChanged;

	event Action<ConfigEnums.GuildBossType, ConfigEnums.GuildBossDifficulty> OnGuildBossChestClaimed;

	List<NetworkGuildBossRevision> GetRevisions();

	int GetRevision(IConfigGuildBoss bossConfig);

	bool IsActiveState(IConfigGuildBoss bossConfig);

	bool IsOpenState(IConfigGuildBoss bossConfig, IConfigGuildBossDifficulty guildBossDifficulty);

	TimeSpan GetTimerTimeSpan();

	TimeSpan GetTimerTimeSpan(IConfigGuildBoss bossConfig);

	IConfigGuildBoss GetActiveGuildBoss();

	long GetReceivedDamage(IConfigGuildBoss bossConfig, IConfigGuildBossDifficulty guildBossDifficulty);

	long GetUserDamage(IConfigGuildBoss bossConfig, IConfigGuildBossDifficulty guildBossDifficulty);

	int GetChestCount(IConfigGuildBoss bossConfig);

	int GetAlerts();

	string GetChestActive(IConfigGuildBoss bossConfig, IConfigGuildBossDifficulty guildBossDifficulty);

	bool CheckEnergy();

	int GetEnergyCost();

	bool IsAlreadyAttacked(string cardId);

	bool IsAlreadyAttacked(int deckIndex);

	bool CheckAlreadyAttacked();

	UniTask<(IDataModelGuildBossChest, IReadOnlyList<IDataModelItem>)> ChestClaim(IConfigGuildBoss bossConfig, IConfigGuildBossDifficulty guildBossDifficulty, CancellationToken token);

	UniTask<long> SendDamage(IConfigGuildBoss guildBoss, IConfigGuildBossDifficulty guildBossDifficulty, long damage, CancellationToken token);

	UniTask<IReadOnlyList<UserDamageInfo>> GetTopUsers(IConfigGuildBoss guildBoss, IConfigGuildBossDifficulty guildBossDifficulty, CancellationToken token);

	bool IsUnlockedShow();

	void SetUnlockedShow();

	bool IsAlert();

	void DisableAlert();

	int GetAttackedCount(IConfigGuildBoss bossConfig, IConfigGuildBossDifficulty guildBossDifficulty);

	NetworkGuildBossDifficultyUserAttackedLast GetUserAttackedLast(IConfigGuildBoss bossConfig, IConfigGuildBossDifficulty guildBossDifficulty);
}
```

### `IFeatureGuildWar.cs`

```csharp
public interface IFeatureGuildWar : IFeature
{
	NetworkGuildWarAction CurrentBattleWarAction { get; set; }

	NetworkGuildWarChampion DefenderChampion { get; set; }

	List<IDataModelCard> TestFightCards { get; set; }

	event Action OnDailyRewardsChanged;

	string GetLeagueName(ConfigEnums.GuildWarLeague league);

	string GetCastlePositionName(ConfigEnums.GuildWarPosition bastion);

	bool IsAvailableGuildWars();

	int GetAllPointsFromSlot(string warId);

	int GetCapturePointsFromBastion(string warId, ConfigEnums.GuildWarPosition position);

	UniTask<NetworkGuildWarAction> GuildWarBattleBegan(string userIdAttacker, string userIdDefender, string userDeckIdAttacker, string userDeckIdDefender, int userDpAttacker, int userDpDefender, int position, int battleStartDpDefender, CancellationToken token);

	UniTask<NetworkGuildWarAction> GuildWarGodBattleBegan(string userIdAttacker, string userIdDefender, string userDeckIdAttacker, string userDeckIdDefender, int userDpAttacker, int userDpDefender, int position, int battleStartDpDefender, int userAltarHpDefender, int battleStartAltarHpDefender, CancellationToken token);

	UniTask<IReadOnlyList<NetworkGuildWarAction>> GuildWarBattleEmpty(string wardId, CancellationToken token);

	UniTask<NetworkRequestBase2<NetworkResultGuildWarBattleResult>> GuildWarBattleComplete(NetworkGuildWarAction guildWarAction, string defenderDeckId, List<string> defenderKilledCards, int cardsCount, int pointsAll, CancellationToken token);

	UniTask<NetworkRequestBase2<NetworkResultGuildWarGodBattleResult>> GuildWarGodBattleComplete(NetworkGuildWarAction guildWarAction, string defenderDeckId, int pointsAll, int altarDamageReceived, CancellationToken token);

	UniTask<IReadOnlyList<NetworkGuildWarLeaderboard>> GetGuildLeaderboard(int week, CancellationToken token);

	IEnumerable<NetworkGuildWarAction> GetGuildWarActions(string warId);

	NetworkGuildWarInfo GetGuildWarInfo(string warId);

	(int, int) GetGuildWarScore(string warId);

	int GetGuildWarBastionScore(string warId, ConfigEnums.GuildWarPosition bastion, bool isOffense);

	Dictionary<string, (NetworkGuildWarChampion, int)> GetGuildWarTopAttackers(string warId);

	Dictionary<string, (NetworkGuildWarChampion, int)> GetGuildWarTopDefenders(string warId);

	(BigNumber, int) CalculateUserDecksPower(NetworkUserInfo userInfo);

	UniTask UpdateChampions(List<string> userIds, bool autoChampions, CancellationToken token);

	bool IsCurrentWar(string warId);

	string GetGuildWarLogPopUpTitle(NetworkGuildWarInfo warInfo);

	string GetGuildWarStartDateString(NetworkGuildWarInfo warInfo);

	NetworkGuildInfo GetEnemyGuildInfo(string guildId);

	NetworkGuildInfo GetEnemyGuildInfoAtUserId(string userId);

	string GetWarEndTimeString(string warId);

	string GetNextWarStartTimeString();

	string GetPreviousWeekDateString();

	DateTime GetNextWarStartTime();

	IReadOnlyList<GuildWarDay> GetCurrentWeek();

	IReadOnlyList<GuildWarDay> GetPreviousWeek();

	NetworkGuildWarInfo? GetCurrentWar(bool isCheckEmptyWar = true);

	NetworkGuildWarInfo? GetWar(DateTime timeUtc);

	bool IsInWar();

	IEnumerable<NetworkGuildWarChampion> GetActiveChampions(string warId, string guildId);

	IEnumerable<NetworkGuildWarChampion> GetAllChampions(string warId, string guildId);

	IEnumerable<NetworkGuildWarChampion> GetPlanedActiveChampions();

	IEnumerable<NetworkGuildWarChampion> GetPlanedAllChampions();

	NetworkGuildWarChampion? GetPlanedSelfChampion();

	NetworkGuildWarChampion GetSelfChampion(string warId);

	NetworkGuildWarChampion? GetCurrentSelfChampion();

	void OpenGuildWarInfoPopUp(ConfigEnums.GuildWarLeague league = ConfigEnums.GuildWarLeague.None, bool showRules = false);

	void OpenGuildWarLogPopUp(string warId);

	void OpenGuildWarTopWarriorsPopUp(string warId);

	void OpenChampionsPopUp(string warId, string guildId, bool isPlanningState);

	bool IsCurrentWarChampion(string userId);

	IReadOnlyList<IGuildWarBastionInfo> GetBastionInfos(string warId, IConfigGuildWarMapLocation locationConfig, bool isDefense, IReadOnlyList<IGuildWarBastionInfo> lastData);

	IReadOnlyList<IGuildWarBastionInfo> GetBastionInfosNextWar(IConfigGuildWarMapLocation locationConfig, IReadOnlyList<IGuildWarBastionInfo> lastData);

	NetworkGuildWarChampion GetChampion(string warId, string userId);

	bool IsInFightAction(NetworkGuildWarAction action);

	bool IsDefenderDead(NetworkGuildWarAction action);

	void SetDisableNewWarAlert();

	int GetGuildWarsRewardsAlert();

	bool IsDailyReward(string warId);

	UniTask CheckDailyReward(CancellationToken token);

	UniTask<bool> CheckWeeklyReward(bool isAddRewards);

	UniTask ClaimWeeklyReward(NetworkGuildWarMetadataLeaderboard leaderboard, IReadOnlyList<IDataModelItem> loot);

	(int, int) CalculateDeckPower(NetworkUserInfo userInfo, bool isGodSlot);

	(int, int) CalculateAltarHealth(NetworkUserInfo userInfo);

	UniTask FillDecks(IEnumerable<NetworkGuildWarChampion> champions, bool attackDeck, CancellationToken token);

	bool IsLockMapLocation(ConfigEnums.GuildWarPosition warPosition, IEnumerable<NetworkGuildWarAction> actions);

	bool IsCaptureBastionBattleEmpty(string warId, int position);

	UniTask FillDecks(IReadOnlyList<IGuildWarBastionInfo> bastionInfos, CancellationToken token);

	int ConvertPosition(ConfigEnums.GuildWarPosition warPosition, int deckIndex);

	(ConfigEnums.GuildWarPosition, int) ConvertPosition(int position);

	UniTask<bool> SelectDeck(ConfigEnums.GuildWarPosition warPosition, int deckIndex, int slot, CancellationToken token);

	bool CheckAlreadyAttacked();

	bool IsAlreadyAttacked(IDeckCard deckCard);

	bool IsAlreadyAttacked(int deckIndex, ConfigEnums.DeckType deckType);

	bool CheckEnergy();

	int GetFilledDecksCount();

	DateTime GetTime();

	DateTime GetCurrentMonday(DateTime currentDate);

	string GetGuildWarDayOfWeekString(string dayOfWeek);
}
```

### `IFeatureGuilds.cs`

```csharp
public interface IFeatureGuilds : IFeature
{
	NetworkGuildInfo? GuildInfo { get; }

	NetworkGuildBosses GuildBosses { get; }

	NetworkGuildWars GuildWars { get; }

	string GuildShard { get; }

	string GuildId { get; }

	GuildRole GuildRole { get; }

	int ActiveGuildJoinRequestCount { get; }

	int ActiveGuildBansCount { get; }

	IReadOnlyList<NetworkGuildInfo> SearchGuilds { get; }

	event Action<NetworkGuildInfo> OnGuildChanged;

	event Action<IDataModelArenaPlayer> OnArenaPlayerChanged;

	event Action OnJoinLeaveGuild;

	event Action<string> OnGuildRemoved;

	event Action<NetworkGuildInfo> OnGuildJoin;

	event Action OnGuildLeave;

	event Action OnSearchGuildsChanged;

	event Action<bool> OnRoleChanged;

	event Action OnGuildChatOpened;

	event Action OnGuildChatClosed;

	event Action<string> OnAnnouncementChanged;

	event Action<string> OnGuildArenaPlayerLeave;

	event Action OnGuildBossesChanged;

	event Action OnGuildInfoUpdated;

	event Action OnGuildWarsChanged;

	event Action OnFragmentRequestQueueChanged;

	void SetGuildInfo(NetworkGuildInfo guildInfo, GuildChangeStatsType type = GuildChangeStatsType.None);

	void JoinGuildInfo(NetworkGuildInfo guildInfo);

	string GetSearchGuildsNextCursor();

	IReadOnlyList<IDataModelItem> GetShopSlotLootById(string slotId, IGameRandom random = null);

	void UpdateShopSlotLoot(string slotId, IGameRandom random = null);

	bool IsNextLeader();

	bool IsSupportGuilds();

	UniTask AutoJoin();

	void OpenGuilds(bool isLoadPanel = false, bool isOpenPopUps = true, Action callBack = null);

	void OpenGuild(NetworkGuildInfo guildInfo, bool isShowPreloader = false, bool isDisableSendWars = false);

	void OpenPlayerInfo(IDataModelArenaPlayer player, NetworkGuildInfo guildInfo, bool attackDeck = false, bool isPlayerInfoUpdated = true, IDataModelArenaLog? log = null);

	void OpenChampionInfo(NetworkGuildWarChampion champion, bool attackDeck = false, int deckIndex = -1, bool forceSelectButtonsState = false);

	UniTask<(bool, bool)> GuildSearch(string nameFilter, bool? isOpen, string language, CancellationToken token);

	UniTask GuildSearchNext(CancellationToken token);

	UniTask<NetworkGuildInfo> GetGuildInfo(CancellationToken token);

	UniTask<NetworkGuildInfo> GuildAutoJoin(string language, bool guildPopup, CancellationToken token);

	UniTask GuildJoinRequest(string guildId, string requestMessage, CancellationToken token);

	UniTask GuildJoinAccept(string userId, string messageId, CancellationToken token);

	UniTask GuildJoinReject(string userId, string messageId, CancellationToken token);

	UniTask<bool> RequestGuildEdit(string guildId, string description, string avatarUrl, bool isOpen, int minRank, string language, int maxCount, CancellationToken token);

	UniTask<bool> GuildAnnouncementUpdate(string message, CancellationToken token);

	UniTask<bool> GuildUserPromote(string userId, CancellationToken token);

	UniTask<bool> GuildUserDemote(string userId, bool clearMessages, CancellationToken token);

	UniTask<bool> GuildLeave(CancellationToken token);

	UniTask<NetworkUserInfo> GuildNextLeaderInfo(CancellationToken token);

	UniTask GuildRequestFragmentsHelp(int maxFragmentsCount, string cardId, CancellationToken token);

	UniTask GuildRequestFragmentSendHelp(IChatMessageFragmentsRequest message, int count, int chapterIndex, CancellationToken token);

	bool IsQueueGuildRequestFragmentSendHelp(string helpId);

	UniTask GuildRequestFragmentsHelpSpeedUp(string messageId, CancellationToken token);

	UniTask<(NetworkGuildInfo, GuildJoinType)> RequestGuildCreate(string name, string description, string avatarUrl, bool isOpen, int minRank, string language, CancellationToken token);

	bool CheckCreateGuild();

	bool IsHaveGuild();

	bool IsMyGuild(string guildId);

	bool IsUserGuild(NetworkGuildInfo guildInfo, string userId);

	bool CheckRoleAction(ConfigEnums.GuildRoleAction roleAction);

	NetworkUserInfo GetUserInfo(string userId);

	TimeSpan GetFragmentsHelpRequestCooldownTime();

	string GetLegendarySundayLeftTime();

	bool CanSendAnnouncement(out TimeSpan o);

	bool CanSendFragmentsHelpRequest();

	int GetAlerts();

	int GetGuildChatAlerts();

	int? GetGuildLevel();

	int? GetCurrentGuildExp();

	void SetActiveGuildJoinRequestCount(int activeGuildJoinRequestCount);

	void SetActiveGuildBansCount(int activeGuildBansCount);

	bool IsRoleChanged(out bool isPromoted);

	void SaveRoleInPlayer();

	bool IsNeedShowJoinedPopUp();

	bool IsNeedShowKickedPopUp();

	void JoinedPopUpShowed();

	void KickedPopUpShowed();

	void InvokeOnGuildChatClosed();

	UniTask<IReadOnlyList<IDataModelItem>> RequestGuildBuyShopItem(IConfigGuildShopSlot configGuildShopSlot, int buyCount, CancellationToken token);

	bool IsGuildShopTimerSlotLocked(IConfigGuildShopSlot slotConfig);

	string GetGuildShopSlotTimerString(IConfigGuildShopSlot slotConfig);

	string GetGuildShopResetTimeString();

	string GetGuildQuestsResetTimeString();

	UniTask<bool> RequestGuildAddExpAsync(int addExp, SourceData source, CancellationToken token);

	void UpdateUserDamage(ConfigEnums.GuildBossType bossType, ConfigEnums.GuildBossDifficulty difficulty, long userDamage, int revision);
}
```

### `IFeatureMarket.cs`

```csharp
public interface IFeatureMarket : IFeature
{
	int GetRefreshPrice { get; }

	TimeSpan GetRefreshTime { get; }

	bool IsCanBuyRefresh { get; }

	int SlotsCount { get; }

	event Action<int> OnSlotPurchase;

	event Action OnLootRefresh;

	IConfigMarketSlot GetUnlockSlotPrice();

	bool IsLock(int id);

	bool IsCanUnlock(int id);

	IDataModelItem GetSlotItem(int id);

	int GetPriceItem(int id);

	void OnOpen();

	void RefreshLoot(Action onComplete = null);

	void PurchaseSlot(Action onComplete = null);

	UniTask PurchaseReward(int id, Action onComplete = null);

	bool IsPurchased(int id);

	bool IsCanBuyItem(int id);

	bool IsCanBuySlot(int id);

	int GetFirstLockSlotId();

	bool IsHaseResourceToBuy(int id);
}
```

### `IFeatureShopPacks.cs`

```csharp
public interface IFeatureShopPacks : IFeature
{
	event Action<string> OnPackPurchase;

	event Action<ConfigEnums.ShopTabs> OnTabChanged;

	Dictionary<ConfigEnums.ShopTabs, Dictionary<string, List<IConfigShopPack>>> GetPacksInfoTabs(string? shopId = null);

	bool IsConfirmPurchaseWindow(string packId);

	bool IsCanShow(string id);

	bool IsLocked(string id);

	UniTask<IReadOnlyList<IDataModelItem>> OnPurchaseButtonClick(string id, Action onComplete, CancellationToken token, bool isAdReward = false);

	UniTask<IReadOnlyList<IDataModelItem>> OnPurchaseButtonClick(string id, int amount, CancellationToken token);

	UniTask OnPurchaseButtonClick(string id, Action onComplete, CancellationToken token, string source);

	bool IsContainsCardSkinItem(string shopId, IConfigCardSkin cardSkin);

	bool HasPackageIcon(string id);

	string GetPacksImageName(string id, bool packInfo = false);

	string GetPacksDescription(string id);

	bool HasTagImage(string id);

	string GetTagImageName(string id);

	string GetLocalizedNameCategory(string category);

	Color GetBackColor(string id);

	string GetLocalizeLabel(string id);

	string GetLocalizeSubtitle(string id);

	string GetPrice(string id, int count = 1);

	int GetResourcePrice(string id);

	IReadOnlyList<IDataModelItem> GetLoot(string id, int amount = 1);

	IGameItemGroup GetGameItemGroup(string id);

	TimeSpan GetCooldownTimer(string id);

	UniTask<bool> PurchaseIapPack(string packId, CancellationToken token);

	bool IsHasResourceToBuy(string id, int amount = 1);

	bool IsShowLootText(string id);

	string GetLootText(string id);

	bool IsNeedShowRefreshText(string id);

	string GetRefreshText(string id, IDataModelShopPack modelShopPack);

	bool IsHaseFree(string id);

	bool IsFull(string id);

	bool IsStock(string id);

	int GetDiscount(string id);

	bool IsHasFreeTab(ConfigEnums.ShopTabs tab);

	void TabChanged(string shopId, ConfigEnums.ShopTabs tabs);

	int GetCountAlerts(ConfigEnums.ShopTabs tab);

	int GetAllCountAlerts();

	ShopPackState GetState(string packId);
}
```

### `IFeaturePlayer.cs`

```csharp
public interface IFeaturePlayer : IFeature
{
	bool NewRankAchieved { get; set; }

	int LastRank { get; set; }

	bool IsArenaBan { get; }

	bool IsGuildsBan { get; }

	bool IsLiveopsBan { get; }

	List<string> ABSegmentsList { get; set; }

	event Action<int> OnPlayerRankChanged;

	event Action<int> OnPlayerAvatarChanged;

	event Action OnPlayerAvatarAdded;

	event Action OnPlayerIsBannedChanged;

	void SetSettings(NetworkPlayerSettings data);

	UniTask<bool> TryCheckProfile(bool ignoreTimer, CancellationToken token);

	string GetUniqueId(bool temp);
}
```

### `IFeatureRank.cs`

```csharp
public interface IFeatureRank : IFeature
{
	bool IsLock(ConfigEnums.LockFeature feature, bool isVisible, out IRankLock lockConfig);

	IReadOnlyList<IRankLock> GetLocks(bool isVisible, int rank, int stage);
}
```

### `IFeatureMissions.cs`

```csharp
public interface IFeatureMissions : IFeature
{
	IEnumerable<IDataModelMission> NotClaimedMissions { get; }

	IEnumerable<IDataModelMission> NotCompleteMissions { get; }

	event Action OnMissionsChanged;

	event Action<IConfigMission> OnMissionCompleted;

	void MissionCompleted(IEventBase eventBase);

	UniTask<IReadOnlyList<IDataModelItem>> MissionClaim(DataTypes.MissionType group, string missionId, CancellationToken token, bool isRewardFromAd = false, int coinsFactor = 1);

	UniTask<IReadOnlyList<IDataModelItem>> MissionsClaim(IReadOnlyCollection<IDataModelMission> missions, CancellationToken token, bool isRewardFromAd = false, int coinsFactor = 1);

	UniTask CheatCompleteMission(DataTypes.MissionType group, string missionId, CancellationToken token);

	IEnumerable<IDataModelMission> GetMissions(Func<IDataModelMission, bool> predicate);

	IDataModelMission GetMission(Func<IDataModelMission, bool> predicate);

	void MissionRefresh();

	bool HasUnclaimedMissions(DataTypes.MissionType missionType);

	int GetUnclaimedMissionsCount(DataTypes.MissionType missionType);

	bool IsMissionLock(DataTypes.MissionType type);
}
```

### `IConfigEquipment.cs`

```csharp
public interface IConfigEquipment
{
	IConfigsSetEquipment SetEquipmentConfig { get; }

	IConfigEquipmentPrimaryStatGeneration EquipmentPrimaryStatGenerationConfig { get; }

	IConfigEquipmentSecondaryStatGeneration EquipmentSecondaryStatGenerationConfigs { get; }

	IConfigItemGenerationDefinitions ItemGenerationDefinitionsConfig { get; }

	IConfigItemGenerationWeights ItemGenerationWeights { get; }

	IConfigEquipmentTable EquipmentTableConfig { get; }

	int MaxSlots { get; }

	IReadOnlyList<string> NotStackTags { get; }

	IReadOnlyList<string> NotHeroTags { get; }

	IReadOnlyList<int> UpgradeOptionsLockByRank { get; }

	IEquipmentRarityConfig GetRarityConfig(EquipmentRarity rarity);

	IConfigEquipmentLockSlot GetLockSlotInfo(EquipmentSlot slot);
}
```

### `IConfigSetEquipment.cs`

```csharp
public interface IConfigSetEquipment
{
	string Id { get; }

	string IconName { get; }

	string TextIconName { get; }

	Color IconColor { get; }

	ConfigEnums.FractionType Fraction { get; }

	string NameLocKey { get; }

	string DescriptionLocKey { get; }

	int CountToBonus { get; }

	IReadOnlyList<IConfigEquipmentEffect> Effects { get; }

	IReadOnlyList<IConfigAbilityBase> Abilities { get; }

	float AutoEquipWeight { get; }

	IReadOnlyList<IConfigSetEquipmentAutoEquipTag> AutoEquipTags { get; }

	IReadOnlyList<IConfigEquipmentElement> EquipmentElement { get; }

	IConfigEquipmentElement GetEquipmentElementConfig(EquipmentSlot slot);
}
```

### `IConfigEquipmentPrimaryStatGeneration.cs`

```csharp
public interface IConfigEquipmentPrimaryStatGeneration
{
	float GetValue(int rank, int level, EquipmentSlot slot, EquipmentAttributeType attributeType);
}
```

### `IConfigEquipmentSecondaryStatGeneration.cs`

```csharp
public interface IConfigEquipmentSecondaryStatGeneration
{
	float GetValue(int rank, EquipmentSlot slot, EquipmentAttributeType attributeType, int attributeLevel, IGameRandom random);

	int GetLevel(EquipmentRarity rarity, int level, int index, EquipmentSlot slot);
}
```

### `IConfigItemGenerationDefinitions.cs`

```csharp
public interface IConfigItemGenerationDefinitions
{
	IReadOnlyList<IConfigItemGenerationDefinition> ItemGenerationDefinitionConfig { get; }

	IConfigItemGenerationDefinition Get(string id);
}
```

### `IConfigItemGenerationWeights.cs`

```csharp
public interface IConfigItemGenerationWeights
{
	IReadOnlyList<IConfigItemGenerationWeight> ItemGenerationWeight { get; }

	IReadOnlyList<IConfigItemGenerationWeight> Get(string id, ConfigEnums.WeightItemType type);
}
```

### `IConfigCardUpgrade.cs`

```csharp
public interface IConfigCardUpgrade
{
	IReadOnlyList<int> CardMaxLevel { get; }

	IReadOnlyList<ILevelExpList> CardLevelExp { get; }

	IReadOnlyList<int> LevelUpSacrificeExp { get; }

	IReadOnlyList<float> LevelUpSacrificeExpMultByLevel { get; }

	IReadOnlyList<IAscensionPrice> AscensionPrices { get; }

	IReadOnlyList<ISoulCraftPrice> SoulCraftPrices { get; }

	int GetBrewIndex { get; }

	IReadOnlyList<ObscuredInt> LevelUpSacrificePrices { get; }

	IReadOnlyList<ObscuredInt> EvolveSacrificePrices { get; }

	IReadOnlyList<ObscuredInt> AbilityUpgradeSacrificePrices { get; }

	int CardBaseMaxLevel(IConfigTownHallCardLevelsCap capConfig);

	int GetCardMaxLevel(int rank, ConfigEnums.RarityType rarityType, IConfigTownHallCardLevelsCap capConfig);

	int GetCardLevelExp(int level, int rank);

	void GetCardLevelByExp(int exp, int rank, int maxLevel, out int level, out int excessExp);

	void GetCardLevelByExpClampToMaxLevel(int exp, int rank, int maxLevel, ConfigEnums.RarityType rarityType, IConfigTownHallCardLevelsCap capConfig, out int level, out int excessExp);

	int GetEvolveClassPointsBonus(ConfigEnums.RarityType rarityType, int rank);
}
```

### `IConfigAscension.cs`

```csharp
public interface IConfigAscension
{
	float StrengthMultiplier { get; }

	float AccuracyModifier { get; }

	float SpellBlockModifier { get; }

	float CritChanceModifier { get; }

	float CritDamageModifier { get; }

	float AntiCritChanceModifier { get; }

	float AntiCritDamageModifier { get; }
}
```

### `IConfigCampaignStage.cs`

```csharp
public interface IConfigCampaignStage
{
	int StageID { get; }

	bool RandomPosition { get; }

	IReadOnlyList<IStageCardsConfig> StageCards { get; }

	float PowerDifferenceExponent { get; }

	int CardsForStars2 { get; }

	int CardsForStars3 { get; }
}
```

### `IConfigDungeons.cs`

```csharp
public interface IConfigDungeons : IConfigCampaign
{
	bool IsDungeonFactionsLocked { get; }

	IReadOnlyList<IDungeonConfig> DungeonsData { get; }

	IReadOnlyList<IDungeonConfig> GetDungeonData { get; }

	new IReadOnlyList<IConfigDungeonChapter> GetChapters { get; }

	new void Init();

	IConfigCampaignStage GetStageData(int id);

	IDungeonConfig GetDungeonDataById(string id);

	IConfigCampaignStage GetStage(int episodeNum, int id);

	IReadOnlyList<IConfigCampaignStage> GetStages();

	new IConfigDungeonChapter GetChapter(int num);
}
```

### `IConfigPVP.cs`

```csharp
public interface IConfigPVP
{
	float MinPowerMultiplier { get; }

	float MaxPowerMultiplier { get; }

	float LowerShiftLimit { get; }

	float UpperShiftLimit { get; }

	int EnemyIdsBufferCount { get; }

	int RatingBottomLine { get; }

	IReadOnlyList<int> LeaguePoints { get; }

	IReadOnlyList<IConfigArenaLeague> Leagues { get; }

	IReadOnlyList<IConfigArenaLeagueDp> ArenaLeagueDps { get; }

	IReadOnlyList<int> LeaguesLevel { get; }

	IReadOnlyList<double> LeaguesPower { get; }

	IReadOnlyList<string> UserNames { get; }

	IReadOnlyList<int> LeaguesRating { get; }

	IReadOnlyList<IPVPFakeCardRarities> FakeCardRarities { get; }

	IReadOnlyList<string> FakeSets { get; }

	float FakeLevelRandomFactor { get; }

	int FakeEquipmentLevelValue { get; }

	float FakeEquipmentLevelFactor { get; }

	float FakeEquipmentRarityFactor { get; }

	float FakeEquipmentRankFactor { get; }

	IDataLoots LeaguesLoot { get; }

	int StartCups { get; }

	int DurationRanking { get; }

	int RefreshHistoryCount { get; }

	int RefreshCost { get; }

	int LeagueLastCount { get; }

	int DailyLossesCount { get; }

	int MaxLogsCount { get; }

	float GenerateBotBasePower { get; }

	float GenerateBotTransitionValue { get; }

	float FirstMult { get; }

	float SecondMult { get; }

	int ArenaRankingUpdateHours { get; }

	float EnemiesRefreshDelay { get; }

	bool SeparateRanking { get; }

	int SeparateRankingSeconds { get; }

	string MatchmakingStart { get; }

	int MatchmakingCount { get; }

	IConfigArenaLeague GetLeague(DataTypes.Leagues league);

	string GetArenaSeasonChest(DataTypes.Leagues league);

	DataTypes.Leagues GetLeague(int cups);
}
```

### `IConfigLoot.cs`

```csharp
public interface IConfigLoot
{
	IReadOnlyList<IGameItemGroup> Groups { get; }

	IGameItemGroup GetGroup(string groupId);
}
```

### `IDataModelEquipment.cs`

```csharp
public interface IDataModelEquipment
{
	ulong Id { get; }

	EquipmentSlot EquipmentSlot { get; }

	EquipmentRarity Rarity { get; }

	int Rank { get; }

	int Level { get; }

	bool IsOld { get; }

	string IdAttributeConfig { get; }

	IReadOnlyList<IDataModelEquipmentAttribute> Attributes { get; }

	string SetId { get; }

	IConfigSetEquipment SetConfig { get; }

	ConfigEnums.FractionType FractionType { get; }

	string IconName { get; }

	string NameKey { get; }

	string SetIcon { get; }

	Color SetIconColor { get; }

	string SetNameLocKey { get; }

	string SetDescriptionLocKey { get; }

	int SetCountToBonus { get; }

	bool MultiSelectAttributes { get; set; }

	bool RandomSecondaryAttributes { get; set; }

	EquipmentViewEnum EquipmentView { get; }

	IConfigEquipmentElement EquipmentElementConfig { get; }

	float GetScore(IDeckCard card);

	bool IsSame(object obj);

	bool IsAttackTypes(out ConfigEnums.AttackTypes attackTypes);

	bool IsFractionType(out ConfigEnums.FractionType fractionType);
}
```

### `IDataModelCard.cs`

```csharp
public interface IDataModelCard
{
	IConfigCard ConfigCard { get; }

	string Id { get; }

	string ConfigId { get; }

	int Rank { get; }

	int Level { get; }

	int Exp { get; }

	int Ascension { get; }

	IReadOnlyList<int> AbilityLevels { get; }

	IReadOnlyList<IDataModelEquipment> Equipments { get; }

	bool IsOld { get; }

	int FoilLevel { get; }

	string FQTN { get; }
}
```

### `IDataModelItem.cs`

```csharp
public interface IDataModelItem
{
	ConfigEnums.GameItemType GetItemType { get; }

	ConfigEnums.ResourceType GetResourceType { get; }

	string GetItemID { get; }

	int GetAmount { get; }

	bool HasHero { get; }

	bool HasUnits { get; }

	bool HasEquipments { get; }

	IDataModelEquipment Equipment { get; }

	IPackageGenerateLoot PackageGenerateLoot { get; }

	bool IsLimited { get; }

	int ItemOrder { get; }

	void SetAmount(int newAmount);

	bool CanMerge(IDataModelItem item);

	bool TryMerge(IDataModelItem item);
}
```

### `IDeckCard.cs`

```csharp
public interface IDeckCard : ICardBase
{
	IDataModelCard DataDeckCard { get; }

	IConfigCard ConfigCard { get; }

	string Name { get; }

	string CardId { get; }

	int Level { get; }

	int Exp { get; }

	int Rank { get; }

	int Ascension { get; }

	bool IsOld { get; }

	bool IsFoil { get; }

	int FoilLevel { get; }

	string FQTN { get; }

	bool IsLeader { get; }

	bool IsGuildBoss { get; }

	bool InCage { get; }

	bool IsSupportFoil { get; }

	bool IsDead { get; }

	bool IsNotCollected { get; }

	IStageCardsConfig StageCardConfig { get; }

	ConfigEnums.BattleTeamType TeamType { get; }

	IDataModelArenaPlayer ArenaPlayer { get; }

	BigNumber Strength { get; }

	float CriticalChance { get; }

	float CriticalDamage { get; }

	float AntiCriticalChance { get; }

	float AntiCriticalDamage { get; }

	BigNumber Power { get; }

	BigNumber BaseStrength { get; }

	float BaseCriticalChance { get; }

	float BaseCriticalDamage { get; }

	float BaseAntiCriticalChance { get; }

	float BaseAntiCriticalDamage { get; }

	float TraitsAntiCriticalChance { get; }

	float TraitsAntiCriticalDamage { get; }

	BigNumber TraitsStrength { get; }

	BigNumber CardSkinsStrength { get; }

	float CardSkinsCriticalChance { get; }

	float CardSkinsCriticalDamage { get; }

	float CardSkinsAntiCriticalChance { get; }

	float CardSkinsAntiCriticalDamage { get; }

	float SkillsCriticalChance { get; }

	float SkillsCriticalDamage { get; }

	BigNumber ArtifactsStrength { get; }

	float ArtifactsCriticalChance { get; }

	float ArtifactsCriticalDamage { get; }

	double GlobalStrengthMultiply { get; }

	BigNumber TownHallStrength { get; }

	BigNumber ArenaStrength { get; }

	double NonEquipPower { get; }

	IConfigAscension AscensionModifiers { get; }

	ConfigEnums.RarityType RarityType { get; }

	ConfigEnums.CardClassType ClassType { get; }

	int RankBase { get; }

	ConfigEnums.CardTypes CardType { get; }

	string AttackTypeName { get; }

	ConfigEnums.AttackTypes AttackType { get; }

	ConfigEnums.AttackPattern AttackPattern { get; }

	int AttackTargetCount { get; }

	ConfigEnums.FractionType FractionType { get; }

	IReadOnlyList<IConfigAbilityBase> Abilities { get; }

	int MaxLevel { get; }

	bool IsMaxLevel { get; }

	bool IsMaxRank { get; }

	bool IsMaxAscension { get; }

	bool IsMaxFoil { get; }

	IReadOnlyList<string> Effects { get; }

	string EffectName { get; }

	float AbilityPowerPoints { get; }

	float ArtifactSetBonus { get; }

	bool IsGods { get; }

	ITribe? Tribe { get; }

	bool IsTrait { get; }

	int TraitLevel { get; }

	bool IsMaxTraitLevel { get; }

	bool IsAbilitiesWithoutAscensionCheck { get; }

	IReadOnlyList<IConfigAbilityBase> GetAbilitiesBySlot(ConfigEnums.AbilitySlot slot);

	IReadOnlyList<IAbilitiesObjects> GetAllAbilitiesBySlot(ConfigEnums.AbilitySlot abilitySlot);

	int GetAbilityLevelBySlot(ConfigEnums.AbilitySlot slot);

	void SetAbilitiesWithoutAscensionCheck();

	string? GetSelectedSkinId();

	int GetAttachedCardSkinsCount();

	IReadOnlyList<NetworkPlayerDeckCardSkin> GetAttachedCardSkins();

	void UpdateStats();

	bool HasTag(string tag);
}
```

### `ICardBase.cs`

```csharp
public interface ICardBase
{
	string SpriteName { get; }
}
```

### `IConfigData.cs`

```csharp
public interface IConfigData
{
	IReadOnlyList<IDataPlayerRank> RanksData { get; }

	IReadOnlyList<IDataDeckDefault> DefaultDeck { get; }

	IReadOnlyList<IDataResource> ResourceData { get; }

	int DefaultLevelOpen { get; }

	IReadOnlyList<string> DefaultCardIds { get; }

	int GetExpToRank(int rank);

	int GetExpSumToRank(int rank);

	int ClampExpToRank(int exp, out int reachedRank);

	int GetRank(int rank, int exp);

	int GetResourceStartValue(ConfigEnums.ResourceType type);

	IInAppProductsConfig CreateInAppProductsConfig();

	bool IsExternalShopAvailable(string productId, out IDataLootConfig bonus);
}
```

### `IConfig.cs`

```csharp
public interface IConfig : IModule
{
	bool IsInitialize { get; }

	IConfigData Data { get; }

	IConfigCampaign Campaign { get; }

	IConfigDungeons Dungeons { get; }

	IConfigMissions Missions { get; }

	IModuleConfigCards Cards { get; }

	IReadOnlyList<IConfigTutorialStage> TutorialStages { get; }

	IConfigMain Main { get; }

	IConfigAI AI { get; }

	IConfigDailyRewards DailyRewards { get; }

	IConfigActivityRewards ActivityRewards { get; }

	IConfigDailyEvents Events { get; }

	IConfigLoot Loot { get; }

	IConfigOffersData Offers { get; }

	IConfigPVP PVP { get; }

	IConfigShopPacks ShopPacks { get; }

	IConfigSummon Summon { get; }

	IConfigCardUpgrade CardUpgrade { get; }

	IConfigGodsUpgrade GodsUpgrade { get; }

	IConfigGodsUpgrade AltarsUpgrade { get; }

	IConfigConverter Converter { get; }

	IConfigDataSegments SegmentsConfig { get; }

	IModuleConfigCreator Creator { get; }

	IConfigEquipment ConfigEquipment { get; }

	ILootPackages LootPackages { get; }

	IConfigRankLocks RankLocks { get; }

	IConfigLoreViewRewards LoreViewRewards { get; }

	IConfigMiniGames MiniGames { get; }

	IConfigGodsSummon GodsSummon { get; }

	IConfigLiveOps LiveOpsConfig { get; }

	IConfigAdRewards AdRewards { get; }

	IConfigAdInterstitial AdInterstitial { get; }

	IConfigFoil ConfigFoil { get; }

	IConfigGuilds ConfigGuilds { get; }

	IConfigGuildDonationLimits ConfigGuildDonationLimits { get; }

	IConfigGuildShop ConfigGuildShop { get; }

	IConfigGuildLevel ConfigGuildLevel { get; }

	IConfigGuildWar DefaultConfigGuildWar { get; }

	IConfigGameData GameData { get; }

	IConfigAbilities Abilities { get; }

	IConfigMarket Market { get; }

	IConfigTags Tags { get; }

	IConfigTribes Tribes { get; }

	IConfigTownHall TownHall { get; }

	IConfigFusion Fuse { get; }

	IPassiveIncomeBuildingsConfig PassiveIncomeBuildings { get; }

	IConfigNotifications ConfigNotifications { get; }

	IFragmentSummonConfig FragmentSummon { get; }

	IConfigCards Heroes { get; }

	IConfigCards Units { get; }

	IConfigCards GodCards { get; }

	IConfigCards AltarCards { get; }

	IConfigTextInputValidator ConfigTextInputValidator { get; }

	IConfigWheelOfFortune WheelOfFortune { get; }

	IConfigRemoteAssets RemoteAssets { get; }

	IConfigSubscribe SubscribeData { get; }

	IConfigLuckyBoard LuckyBoard { get; }

	IConfigAvatars Avatars { get; }

	IConfigCompensations Compensations { get; }

	IConfigGods Gods { get; }

	IConfigTraits Traits { get; }

	IConfigSoftCurrency SoftCurrency { get; }

	ICodeContainerJint CodeContainerJint { get; }

	IConfigDecks ConfigDecks { get; }

	IConfigCardSkins CardSkins { get; }

	bool IsLoad { get; }

	event Action OnInitialized;

	void Initialize(IConfigGlobal globalConfig, Func<bool> isLoad);

	UniTask Initialize(IDictionary<string, Entity> entityData);

	IConfigGuildWar GetConfigGuildWar(string shard);

	int CalculateRewardOrder(IDataModelItem item);
}
```

### `IGameItemWeight.cs`

```csharp
public interface IGameItemWeight
{
	float Weight { get; }

	IDataLootConfig Item { get; }

	void SetWeight(float newWeight);
}
```

### `IDataPrice.cs`

```csharp
public interface IDataPrice
{
	string ID { get; }

	ConfigEnums.PurchasedCurrency Currency { get; }

	string Price { get; }

	ConfigEnums.PurchasedProduct Product { get; }

	string Amount { get; }

	string Other { get; }

	IReadOnlyList<int> PriceList { get; }

	int GetPriceWithShift(IReadOnlyDictionary<string, int> shifts);
}
```

### `IResourcePrice.cs`

```csharp
public interface IResourcePrice
{
	ConfigEnums.ResourceType ResourceType { get; }

	int ResourceAmount { get; }

	IResourcePrice ConvertType(ConfigEnums.ResourceType newType, float amountMultiplier = 1f);
}
```

### `ILootPackage.cs`

```csharp
public interface ILootPackage
{
	string Id { get; }

	string Name { get; }

	string Description { get; }

	string Icon { get; }

	string AdditionalIcon { get; }

	int SortPriority { get; }

	Color Color { get; }

	ConfigEnums.LootGroupType GroupMode { get; }

	IGameItemGroup GameItemGroup { get; }
}
```

### `ILootPackages.cs`

```csharp
public interface ILootPackages
{
	IReadOnlyList<ILootPackage> LootPackageConfigs { get; }

	ILootPackage Get(string id);
}
```

### `IStageCardsConfig.cs`

```csharp
public interface IStageCardsConfig
{
	string Name { get; }

	int Level { get; }

	int Count { get; }

	int Rank { get; }

	int Ascension { get; }

	int AccuracyModifier { get; }

	int SpellBlockModifier { get; }

	int CriticalChanceModifier { get; }

	int CriticalDamageModifier { get; }

	int AntiCriticalChanceModifier { get; }

	int AntiCriticalDamageModifier { get; }

	bool IsLeader { get; }

	int GodDeckPosition { get; }
}
```

## Next steps

- Manually review the 243 mapped config files and the unexamined extracted contracts; the ledger is not a substitute for reading their bodies. Prioritize parsing/loading, progression, equipment generation, mode rules and reward transactions.
- Trace equivalent classes across `BlackDeck.Feature`, `BlackDeck.Data`, alternative C# output, ISIL and dump. Only connect representations with evidence; unresolved instructions and default-return stubs do not establish formulas.
- Third-party and generated code must be identified and reviewed separately; do not mistake the approximately 54,641 archive entries for 54,641 unique first-party gameplay source files.

## Selected feature ISIL samples (not complete reconstruction)

The matching `source-code/cpp2il_isil/IsilDump/BlackDeck.Feature/` files were sampled for `FeatureCampaign.StarsByCards`, `CountAliveCards`, `FeatureCardEvolve.GetSacrificeCountForEvolve`/`IsCardReadyToEvolve`, and `FeatureResources.HasResource`. The two evolution samples contain named calls to corresponding `DataFeatureCardEvolve` methods, suggesting that the wrapper delegates those queries to a data-feature layer; the ultimate rules were not reviewed. The campaign and resource samples include unimplemented comparison/conditional and/or indirect-call instructions. Their exact formulas cannot be recovered reliably from those snippets. They do not justify assuming thresholds, alive-card eligibility, or resource checks.
