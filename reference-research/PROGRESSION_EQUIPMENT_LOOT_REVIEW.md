# Progression, equipment and loot — configuration source review

Source commit `16d344fad82b741779e8fe5505907d87e524aaca`. This pass reviews the declarations and exported method/property bodies of 52 `BlackDeck.Config` files. The classes mostly contain serialized fields and stubbed getters or methods; field names and signatures show data shapes, not operational rules or actual values. No data, art or sound was inspected.

## Findings and limitations

- `AscensionConfig` contains a Strength multiplier and modifiers for accuracy, spell block, critical chance/damage and anti-critical chance/damage. That does not specify whether or when each modifier is applied. `LevelExpList` contains integer values; price/config types expose tables but not concrete serialized entries.
- `ConfigEquipment` references set data, primary/secondary-stat generation, item-generation definitions/weights, pricing tables, max-slot configuration, tag restrictions, rarity and locked-slot configuration. Existence of `maxSlots` does not establish its value or the project rule of nine slots.
- `SetEquipmentConfig` declares `countToBonus`, equipment effects, ability definitions, fraction, auto-equip weighting/tags and elements. Threshold and fractional restrictions depend on actual data and runtime behavior; names do not establish stacking.
- `EquipmentTableConfig` references level/rank prices and rarity/set/rank/slot multipliers; it declares buy/sell/upgrade-price and weighted-random methods, whose exported bodies are stubs. Cost formula, rounding, currencies and probability are unknown.
- Loot configuration includes groups, packages, group modes, loot entries and item-generation weights. Declared modes and types alone do not prove independent versus mutually exclusive rolls, drop tables, duplicate handling or server validation.
- `LootPackageConfig` includes CSV field annotations and parse/serialization method signatures. This is evidence of a configuration ingestion path, not proof that a particular CSV export exists or is complete. Actual loader and data sources remain to be traced.

## Per-file declaration ledger

Paths are relative to `unity-scripts/BlackDeck.Config/BlackDeck/Config/`. Direct field names include serialized fields, constants and runtime caches; inherited fields and behavior are not reproduced. Method signatures indicate capability, not correct runtime behavior.

| File | Declared type | Direct fields | Method names |
| --- | --- | --- | --- |
| `AscensionConfig.cs` | `AscensionConfig : IConfigAscension` | `StrengthMultiplier`, `AccuracyModifier`, `SpellBlockModifier`, `CritChanceModifier`, `CritDamageModifier`, `AntiCritChanceModifier`, `AntiCritDamageModifier` | None found directly |
| `AscensionPrice.cs` | `AscensionPrice : IAscensionPrice, ISerializationCallbackReceiver` | `AttackType`, `IsHero`, `Rarity`, `Ascension`, `PriceItems`, `_obscuredAscension` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `LevelExpList.cs` | `LevelExpList : ILevelExpList` | `Values` | None found directly |
| `SoulCraftPrice.cs` | `SoulCraftPrice : ISoulCraftPrice, ISerializationCallbackReceiver` | `TargetResourceType`, `Price`, `_obscuredTargetResourceType`, `_obscuredPrice` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `TownHallCardLevelCapConfig.cs` | `TownHallCardLevelCapConfig : IConfigTownHallCardLevelCap, ISerializationCallbackReceiver` | `cardBonusLevel`, `levelPointsPrice`, `_cardBonusLevel`, `_levelPointsPrice` | `OnBeforeSerialize`, `OnAfterDeserialize`, `IsValid` |
| `TownHallCardLevelsCapInfoConfig.cs` | `TownHallCardLevelsCapInfoConfig : IConfigTownHallCardLevelsCap, ISerializationCallbackReceiver` | `epicCardMaxBonusLevel`, `legendaryCardMaxBonusLevel`, `_epicCardMaxBonusLevel`, `_legendaryCardMaxBonusLevel` | `OnBeforeSerialize`, `OnAfterDeserialize`, `IsValid` |
| `ConfigFoilLevel.cs` | `ConfigFoilLevel : IConfigFoilLevel, ISerializationCallbackReceiver` | `foilLevel`, `legendaryPriceEssence`, `epicPriceEssence`, `rarePriceEssence`, `power`, `criticalChance`, `criticalDamage`, `_obscuredLegendaryPriceEssence`, `_obscuredEpicPriceEssence`, `_obscuredRarePriceEssence` | `GetFoilLevelPrice`, `IsValid`, `OnBeforeSerialize`, `OnAfterDeserialize` |
| `ConfigTraitLevel.cs` | `ConfigTraitLevel : IConfigTraitLevel` | `level`, `coinPrice`, `starDustPrice`, `cardsCount`, `cardRank`, `classPoints`, `levelPoints`, `strengthBonus`, `antiCriticalChance`, `antiCriticalDamage` | `IsValid` |
| `ConfigEquipment.cs` | `ConfigEquipment : BaseConfig, IConfigEquipment` | `setEquipmentConfig`, `equipmentPrimaryStatGenerationConfig`, `equipmentSecondaryStatGenerationConfig`, `itemGenerationDefinitionsConfig`, `itemGenerationWeights`, `equipmentTableConfig`, `maxSlots`, `notStackTags`, `notHeroTags`, `rarityConfigs`, `lockSlotConfigs`, `upgradeOptionsLockByRank` | `GetRarityConfig`, `GetLockSlotInfo` |
| `EquipmentEffectConfig.cs` | `EquipmentEffectConfig : IConfigEquipmentEffect` | `_type`, `_value` | None found directly |
| `EquipmentElementConfig.cs` | `EquipmentElementConfig : IConfigEquipmentElement` | `_slot`, `_iconName`, `_desctiptionLocKey` | None found directly |
| `EquipmentLockSlotConfig.cs` | `EquipmentLockSlotConfig : IConfigEquipmentLockSlot` | `slotType`, `lockSlotType`, `value` | None found directly |
| `EquipmentPrimaryStatConfig.cs` | `EquipmentPrimaryStatConfig : EquipmentSecondaryStatConfig, IConfigEquipmentPrimaryStat, IConfigEquipmentSecondaryStat, IEquipmentSlotConfig` | `level` | None found directly |
| `EquipmentPrimaryStatGenerationConfig.cs` | `EquipmentPrimaryStatGenerationConfig : BaseConfig, IConfigEquipmentPrimaryStatGeneration, IAutoConfigurable` | `equipmentPrimaryStatConfigs`, `_statsMap` | `GetValue`, `GetEquipmentPrimaryStatConfig`, `UpdateConfig` |
| `EquipmentRarityConfig.cs` | `EquipmentRarityConfig : IEquipmentRarityConfig` | `rarity`, `mainColor`, `backGroundColor` | None found directly |
| `EquipmentSecondaryStatConfig.cs` | `EquipmentSecondaryStatConfig : EquipmentSlotConfig, IConfigEquipmentSecondaryStat, IEquipmentSlotConfig` | `rank`, `attributeType`, `value` | None found directly |
| `EquipmentSecondaryStatGenerationConfig.cs` | `EquipmentSecondaryStatGenerationConfig : BaseConfig, IConfigEquipmentSecondaryStatGeneration, IAutoConfigurable` | `randomMultipliers`, `equipmentSecondaryStatConfigs`, `equipmentSecondaryStatLevelConfigs`, `_levelMap`, `_statsMap` | `GetLevel`, `GetValue`, `GetEquipmentSecondaryStatLevelConfig`, `GetEquipmentSecondaryStatConfigs`, `GetValue`, `UpdateConfig` |
| `EquipmentSecondaryStatLevelConfig.cs` | `EquipmentSecondaryStatLevelConfig : EquipmentSlotConfig, IConfigEquipmentSecondaryStatLevel, IEquipmentSlotConfig` | `rarity`, `level`, `index`, `attributeLevel` | None found directly |
| `EquipmentSlotConfig.cs` | `EquipmentSlotConfig : IEquipmentSlotConfig` | `slot`, `_isEquipment` | `IsCheckSlot` |
| `EquipmentTableConfig.cs` | `EquipmentTableConfig : BaseConfig, IConfigEquipmentTable, IAutoConfigurable` | `upgradePriceByRankAndLevels`, `rarityMultipliers`, `setMultipliers`, `rankMultipliers`, `slotMultipliers`, `basePrices`, `counterWeights`, `extraSellPriceByRankAndLevels`, `_attributeLevelBuyRarity` | `GetAttributeLevelByRarity`, `GetSellPrice`, `GetBuyPrice`, `GetEquipmentMultiplier`, `GetPriceLevelUp`, `GetRandomWeightsValue`, `GetRandomValue`, `GetExtraSellPrice`, `UpdateConfig` |
| `SetEquipmentAutoEquipTag.cs` | `SetEquipmentAutoEquipTag : IConfigSetEquipmentAutoEquipTag` | `tag`, `weight` | None found directly |
| `SetEquipmentConfig.cs` | `SetEquipmentConfig : BaseConfig, IConfigSetEquipment` | `id`, `iconName`, `textIconName`, `iconColor`, `fraction`, `countToBonus`, `effectConfigs`, `abilities`, `equipmentElement`, `autoEquipWeight`, `autoEquipTags` | `GetEquipmentElementConfig` |
| `SetEquipmentConfigs.cs` | `SetEquipmentConfigs : BaseConfig, IConfigsSetEquipment` | `_setsCache`, `setEquipmentConfigs` | `Get` |
| `ItemGenerationDefinitionConfig.cs` | `ItemGenerationDefinitionConfig : IConfigItemGenerationDefinition` | `id`, `slot`, `set`, `rarity`, `rank`, `primaryStat`, `stats` | None found directly |
| `ItemGenerationDefinitionsConfig.cs` | `ItemGenerationDefinitionsConfig : BaseConfig, IConfigItemGenerationDefinitions, IAutoConfigurable` | `_itemGenerationDefinitionConfig` | `Get`, `UpdateConfig` |
| `ItemGenerationWeightConfig.cs` | `ItemGenerationWeightConfig : IConfigItemGenerationWeight` | `id`, `type`, `filterType`, `filter`, `weights` | `GetRandomValue` |
| `ItemGenerationWeightsConfig.cs` | `ItemGenerationWeightsConfig : BaseConfig, IConfigItemGenerationWeights, IAutoConfigurable` | `itemGenerationWeight` | `Get`, `UpdateConfig` |
| `BasePriceConfig.cs` | `BasePriceConfig : ISerializationCallbackReceiver` | `sellCoin`, `buyCoin`, `_obscuredSellCoin`, `_obscuredBuyCoin` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `CounterWeightsConfig.cs` | `CounterWeightsConfig` | `level`, `weights` | `Add` |
| `ExtraSellPriceByLevelConfig.cs` | `ExtraSellPriceByLevelConfig : ISerializationCallbackReceiver` | `level`, `price`, `_obscuredLevel`, `_obscuredPrice` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `ExtraSellPriceByRankAndLevelConfig.cs` | `ExtraSellPriceByRankAndLevelConfig` | `rank`, `prices` | `Add` |
| `RarityMultiplierConfig.cs` | `RarityMultiplierConfig` | `rarity`, `multiplier` | None found directly |
| `RankMultiplierConfig.cs` | `RankMultiplierConfig` | `rank`, `multiplier` | None found directly |
| `SetMultiplierConfig.cs` | `SetMultiplierConfig` | `setId`, `multiplier` | None found directly |
| `SlotMultiplierConfig.cs` | `SlotMultiplierConfig` | `slot`, `multiplier` | None found directly |
| `UpgradePriceByLevelConfig.cs` | `UpgradePriceByLevelConfig : ISerializationCallbackReceiver` | `level`, `price`, `_obscuredLevel`, `_obscuredPrice` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `UpgradePriceByRankAndLevelConfig.cs` | `UpgradePriceByRankAndLevelConfig` | `rank`, `prices` | `Add` |
| `DataLoot.cs` | `DataLoot : IDataLoot` | `loot` | None found directly |
| `DataLootConfig.cs` | `DataLootConfig : IDataLootConfig, ISerializationCallbackReceiver` | `limit`, `mode`, `parameterA`, `parameterB`, `parameterC`, `_obscuredMode`, `_obscuredParameterA`, `_obscuredParameterB`, `_obscuredParameterC`, `_obscuredLimit` | `Create`, `Create`, `CreateList`, `OnBeforeSerialize`, `OnAfterDeserialize`, `Clone`, `EncryptData` |
| `DataLootEvent.cs` | `DataLootEvent : DataLootStage, IDataLootEvent, IDataLootStage, IDataLoot` | `visibleLootCount` | None found directly |
| `DataLootStage.cs` | `DataLootStage : DataLoot, IDataLootStage, IDataLoot, ISerializationCallbackReceiver` | `staminaCost`, `cardUpgradeAfterBattle`, `_obscuredStaminaCost` | `OnBeforeSerialize`, `OnAfterDeserialize` |
| `DataLootStages.cs` | `DataLootStages : IDataLootStages` | `loots` | None found directly |
| `DataLoots.cs` | `DataLoots : IDataLoots` | `loot` | None found directly |
| `GameItemGroup.cs` | `GameItemGroup : IGameItemGroup, ISerializationCallbackReceiver` | `groupID`, `groupType`, `amount`, `weight`, `items`, `itemGroupRaw` | `GetLootItems`, `IsContainsCardSkin`, `Initialize`, `GetAllLootItems`, `OnBeforeSerialize`, `OnAfterDeserialize` |
| `GameItemWeight.cs` | `GameItemWeight : IGameItemWeight, ISerializationCallbackReceiver` | `weight`, `item`, `_obscuredWeight` | `SetWeight`, `OnBeforeSerialize`, `OnAfterDeserialize`, `EncryptData` |
| `LootConfig.cs` | `LootConfig : BaseConfig, IConfigLoot, IAutoConfigurable` | `groups` | `GetGroup`, `UpdateConfig` |
| `LootPackageConfig.cs` | `LootPackageConfig : ILootPackage, ISerializationCallbackReceiver` | `id`, `name`, `description`, `icon`, `additionalIcon`, `sortPriority`, `color`, `groupMode`, `itemGroupRaw`, `gameItemGroup` | `ParseGameItemGroup`, `OnBeforeSerialize`, `OnAfterDeserialize` |
| `LootPackagesConfig.cs` | `LootPackagesConfig : BaseConfig, ILootPackages, IAutoConfigurable` | `lootPackageConfig`, `_lootPackageCache` | `Get`, `UpdateConfig` |
| `DataPrice.cs` | `DataPrice : IDataPrice, ISerializationCallbackReceiver` | `id`, `currency`, `price`, `product`, `amount`, `other`, `priceList`, `_obscuredCurrency`, `_obscuredPrice`, `_obscuredAmount` | `GetPriceWithShift`, `OnBeforeSerialize`, `OnAfterDeserialize` |
| `ResourcePrice.cs` | `ResourcePrice : IResourcePrice, ISerializationCallbackReceiver` | `resourceType`, `resourceAmount`, `_obscuredResourceType`, `_obscuredResourceAmount` | `ConvertType`, `OnBeforeSerialize`, `OnAfterDeserialize` |
| `ConfigSoftCurrency.cs` | `ConfigSoftCurrency : BaseConfig, IConfigSoftCurrency` | `items`, `_itemsMap` | `HasSoftCurrency`, `IsHidden`, `PlacesOfReceipt`, `IsSoftCurrencyExpire`, `TryGetResourceExchange` |
| `SoftCurrencyItem.cs` | `SoftCurrencyItem` | `id`, `isHidden`, `places`, `startTimeUtc`, `endTimeUtc`, `resourceExchange` | None found directly |

## Follow-up

- Trace referenced interfaces and runtime callers for gear application, generation, sacrifice, loot rolls and inventory transactions before deriving behavior.
- Find configuration ingestion and distinguish local data from remote service results. Confirm actual values separately; never infer them from stub return values.
- The reference calls these files `Equipment`; Deck of Doom uses its own definitions and original naming/visual identity. The current proposed slot and progression numbers in `GAME_RULES.md` are project plans, not source-verified facts.
