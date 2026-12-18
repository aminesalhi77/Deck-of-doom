# Configuration research — card, ability and campaign declarations

Source: reference commit `16d344fad82b741779e8fe5505907d87e524aaca`. This pass reviews 69 specific `unity-scripts/BlackDeck.Config/BlackDeck/Config/*.cs` files and selected battle/card enums in `unity-scripts/BlackDeck.Core/BlackDeck/ConfigEnums.cs`. The index records a signature-level pass, not recovered behavior. All 69 files were opened and their declarations examined; the per-file ledger below lists class/struct inheritance and directly declared fields. It intentionally excludes generated property getter output from evidence because these are decompiler defaults. No runtime asset values, server rules, formulas or artwork were inspected in this pass.

## Core findings and design consequences

- **Card definition, not runtime instance:** `CardConfig` declares faction (`FractionType` spelling in source), rarity, card/attack/class types, attack pattern/count, Strength, accuracy, spell block, critical and anti-critical fields, resurrection cap, tags and four ability-list slots (attack, two passive, leader). There are methods to retrieve ability by slot and by level/ascension, but their bodies are stubs. No formula or values follow from field names.
- **Abilities are configured along multiple axes:** `AbilityBaseObject` declares triggers, target count/type/filter/priority/tags, turn and trigger limits, duration and its category, probability-related fields, value/value type, suppression and side mirroring. The tooltip on `calculateTurnsBeforeGiftCards` limits intended editor use to the named trigger; it is not proof of runtime enforcement. Do not assume that a zero value means unlimited, disabled, or default.
- **Level/ascension bundles:** `AbilitiesObjects` holds `level`, `ascension` and an ability list. `AbilitiesConfigs` separately references foil and class/rarity ability configurations and special abilities. These declarations do not prove precisely when or how abilities unlock, stack, or replace one another.
- **Specializations carry distinct data:** summoning declares source, skill inheritance, card, count, opposing side and deck permission; transformation declares skill/effect/damage inheritance, mode and card; resurrection declares a turn parameter. Their exact semantics, sequencing, validity checks and numeric settings remain unverified. Several apparently empty subclasses may rely entirely on base fields and runtime type dispatch; do not treat their empty body as an absent effect.
- **Campaign data hierarchy:** `CampaignConfig` declares chapters, chapter/map positions, loot stage data and difficulty-indexed stage collections. `CampaignChapter` references level IDs. `CampaignStage` declares an ID, random-position flag, power-difference exponent, card list and two star-related thresholds. `StageCardsConfig` declares card name, level, count, rank, ascension, stat modifiers, leader flag and a `godDeckPosition` editor range of 0–5. That range is specific to that field and does not establish normal board dimensions or slot meaning. Star threshold names do not prove which cards are counted or when.
- **Progression data:** `CardUpgradeConfig` declares level-experience data, sacrifice prices/experience, evolution and ability-upgrade prices, ascension and soul-craft prices, class-point bonuses and max-level query signatures. `CardUpgradeConfigRaw` has raw ascension data. Values, constraints, rounding and calculations are not available in these stubbed code bodies.
- **Deck data:** `ConfigDecks` declares a list of deck identifiers and a god-deck fullness flag; `DataDeckDefault` declares deck ID, starting card IDs and leader ID. It does not establish deck size or duplicate restrictions.
- **Independent design:** represent definitions, battle instances, placement, trigger policies and save data separately in GDScript; validate references and bounds, model deterministic event order and explicit RNG, and add original tuning only after rules are specified. UI should consume events without owning simulation. Maintain PC-first Godot 4.7 and defer portrait work.

## Review ledger: declarations by file

All paths below are relative to `unity-scripts/BlackDeck.Config/BlackDeck/Config/`. Field lists contain **direct declarations only**, including nonserialized caches/constants, not inherited fields. Methods and property getters were inspected as signatures/stubs; this table does not infer execution. A lack of local fields does not mean the class lacks inherited configuration.

| File | Type and inheritance | Direct field names (source spelling) |
| --- | --- | --- |
| `AbilitiesConfigs.cs` | `AbilitiesConfigs : BaseConfig, IConfigAbilities, IAutoConfigurable` | `specialAbilities`, `foilAbilityConfig`, `warriorEpicAbilityConfig`, `warriorLegendaryAbilityConfig`, `supportEpicAbilityConfig`, `supportLegendaryAbilityConfig`, `mageEpicAbilityConfig`, `mageLegendaryAbilityConfig`, `rogueEpicAbilityConfig`, `rogueLegendaryAbilityConfig`, `tankEpicAbilityConfig`, `tankLegendaryAbilityConfig`, `_specialAbilities` |
| `AbilitiesObjects.cs` | `AbilitiesObjects : IAbilitiesObjects` | `level`, `ascension`, `abilities` |
| `AbilitiesTargetTags.cs` | `AbilitiesTargetTags : IAbilitiesTargetTags` | `tags` |
| `AbilitiesWeightTags.cs` | `AbilitiesWeightTags : IAbilitiesWeightTags` | `weight`, `tags` |
| `AbilityActiveHealObject.cs` | `AbilityActiveHealObject : AbilityBaseObject, IConfigAbilityHeal` | `isSkipMaxHealthCheck` |
| `AbilityAttackObject.cs` | `AbilityAttackObject : AbilityBaseObject` | None found directly |
| `AbilityBaseObject.cs` | `AbilityBaseObject : BaseConfig, IConfigAbilityBase` | `tags`, `selfIconString`, `afflictedIconString`, `statusIconString`, `selfIcon`, `afflictedIcon`, `statusIcon`, `abilityRarityType`, `localizationKey`, `propertyLocalizationKeys`, `shortLocalizationKey`, `effectLocalizationKey`, `localizationCustomValue`, `effectQuality`, `powerPoints`, `balance`, `useStrength`, `triggerType`, `targetCount`, `targetType`, `targetFilterType`, `targetPriorityMode`, `targetTags`, `calculateTurnsBeforeGiftCards`, `turns`, `limit`, `limitTriggersPerTurn`, `limitPerTurn`, `targetLimit`, `duration`, `removeOnDeath`, `chanceOfTrigger`, `useAccuracy`, `checkChanceOnTrigger`, `durationType`, `value`, `staticValue`, `valueType`, `extraSuppressCheck`, `mirrorToOpposingSide`, `increaseLimitWithoutTarget` |
| `AbilityBossShieldObject.cs` | `AbilityBossShieldObject : AbilityBaseObject` | None found directly |
| `AbilityBuffObject.cs` | `AbilityBuffObject : AbilityBaseObject` | None found directly |
| `AbilityChainDamageObject.cs` | `AbilityChainDamageObject : AbilityBaseObject, IConfigAbilityChainDamage` | `maxBounces` |
| `AbilityChangeControlObject.cs` | `AbilityChangeControlObject : AbilityBaseObject, IConfigAbilityChangeControl` | `exchange`, `allowDeck` |
| `AbilityChargeAltarObject.cs` | `AbilityChargeAltarObject : AbilityBaseObject, IConfigAbilityChargeAltar` | `isNegativeValue` |
| `AbilityDamageMultiplierObject.cs` | `AbilityDamageMultiplierObject : AbilityBaseObject` | None found directly |
| `AbilityDamageObject.cs` | `AbilityDamageObject : AbilityBaseObject` | None found directly |
| `AbilityDebuffObject.cs` | `AbilityDebuffObject : AbilityBaseObject` | None found directly |
| `AbilityDestroyObject.cs` | `AbilityDestroyObject : AbilityBaseObject, IConfigAbilityDestroy` | `exile`, `abilityFxType` |
| `AbilityDispelObject.cs` | `AbilityDispelObject : AbilityBaseObject, IConfigAbilityDispel` | `isShowFX`, `dispelTargetTags` |
| `AbilityDistributeObject.cs` | `AbilityDistributeObject : AbilityBaseObject, IConfigAbilityDistribute` | `abilities` |
| `AbilityEvasionObject.cs` | `AbilityEvasionObject : AbilityBaseObject` | None found directly |
| `AbilityFireObject.cs` | `AbilityFireObject : AbilityBaseObject` | None found directly |
| `AbilityFocusObject.cs` | `AbilityFocusObject : AbilityBaseObject` | None found directly |
| `AbilityForceMeleeObject.cs` | `AbilityForceMeleeObject : AbilityBaseObject` | None found directly |
| `AbilityFrostObject.cs` | `AbilityFrostObject : AbilityBaseObject` | None found directly |
| `AbilityGodPhaseOutObject.cs` | `AbilityGodPhaseOutObject : AbilityPhaseOutObject` | None found directly |
| `AbilityHealObject.cs` | `AbilityHealObject : AbilityBaseObject, IConfigAbilityHeal` | `isSkipMaxHealthCheck` |
| `AbilityIdleObject.cs` | `AbilityIdleObject : AbilityBaseObject, IConfigAbilityIdle` | `canAttack`, `showUI` |
| `AbilityLightningObject.cs` | `AbilityLightningObject : AbilityBaseObject` | None found directly |
| `AbilityLimitEffectValueObject.cs` | `AbilityLimitEffectValueObject : AbilityBaseObject, IConfigAbilityLimitEffectValue` | `limitTargetTags` |
| `AbilityMageLuck.cs` | `AbilityMageLuck : AbilityBaseObject` | None found directly |
| `AbilityModifyAltarDamageObject.cs` | `AbilityModifyAltarDamageObject : AbilityBaseObject, IConfigAbilityModifyAltarDamage` | `isNegativeValue` |
| `AbilityModifyAttackPatternObject.cs` | `AbilityModifyAttackPatternObject : AbilityBaseObject, IConfigAbilityModifyAttackPattern` | `additionalTargets` |
| `AbilityModifyDurationObject.cs` | `AbilityModifyDurationObject : AbilityBaseObject, IConfigAbilityModifyDuration` | `abilityTargetTags` |
| `AbilityModifyValueObject.cs` | `AbilityModifyValueObject : AbilityBaseObject, IConfigAbilityModifyValue` | `abilityTargetTags` |
| `AbilityNoneObject.cs` | `AbilityNoneObject : AbilityBaseObject, IConfigAbilityNone` | `isResolveImmediately` |
| `AbilityPhaseOutObject.cs` | `AbilityPhaseOutObject : AbilityBaseObject, IAbilityPhaseOutObject, IConfigAbilityBase` | None found directly |
| `AbilityPiercingObject.cs` | `AbilityPiercingObject : AbilityBaseObject` | None found directly |
| `AbilityPoisonObject.cs` | `AbilityPoisonObject : AbilityBaseObject` | None found directly |
| `AbilityProtectionObject.cs` | `AbilityProtectionObject : AbilityBaseObject` | None found directly |
| `AbilityResistObject.cs` | `AbilityResistObject : AbilityBaseObject, IConfigAbilityResist` | `resistTargetTags` |
| `AbilityResurrectionObject.cs` | `AbilityResurrectionObject : AbilityBaseObject, IConfigAbilityResurrection` | `resurrectionTurns` |
| `AbilityRogueDagger.cs` | `AbilityRogueDagger : AbilityBaseObject` | None found directly |
| `AbilityShieldObject.cs` | `AbilityShieldObject : AbilityBaseObject` | None found directly |
| `AbilityStatBuffObject.cs` | `AbilityStatBuffObject : AbilityBaseObject, IConfigAbilityStatBuff` | `statsType` |
| `AbilityStatDebuffObject.cs` | `AbilityStatDebuffObject : AbilityBaseObject, IConfigAbilityStatDebuff` | `statsType` |
| `AbilityStatEffectObject.cs` | `AbilityStatEffectObject : AbilityBaseObject, IConfigAbilityStatEffect` | `statsType` |
| `AbilityStealthObject.cs` | `AbilityStealthObject : AbilityBaseObject` | None found directly |
| `AbilitySummoningObject.cs` | `AbilitySummoningObject : AbilityBaseObject, IConfigAbilitySummoning` | `skillsInheritSource`, `summonSource`, `summonCard`, `summonCount`, `opponentSide`, `allowDeck` |
| `AbilitySupportBuff.cs` | `AbilitySupportBuff : AbilityBaseObject` | None found directly |
| `AbilitySupportParry.cs` | `AbilitySupportParry : AbilityBaseObject` | None found directly |
| `AbilitySupportPurify.cs` | `AbilitySupportPurify : AbilitySuppressEffectObject` | None found directly |
| `AbilitySuppressAbilityObject.cs` | `AbilitySuppressAbilityObject : AbilitySuppressEffectObject` | None found directly |
| `AbilitySuppressEffectObject.cs` | `AbilitySuppressEffectObject : AbilityBaseObject, IConfigAbilitySuppress` | `isShowFX`, `suppressTargetTags` |
| `AbilityTankArmor.cs` | `AbilityTankArmor : AbilityBaseObject, IConfigAbilityTankArmor` | `armorChance` |
| `AbilityTrampleObject.cs` | `AbilityTrampleObject : AbilityBaseObject` | None found directly |
| `AbilityTransformationObject.cs` | `AbilityTransformationObject : AbilityBaseObject, IConfigAbilityTransformation` | `skillsInheritSource`, `inheritEffects`, `inheritDamage`, `transformInto`, `transformationCard` |
| `AbilityTriggerObject.cs` | `AbilityTriggerObject : AbilityBaseObject, IConfigAbilityTrigger` | `triggerTags` |
| `AbilityWarriorSecondWind.cs` | `AbilityWarriorSecondWind : AbilityBaseObject` | None found directly |
| `CardConfig.cs` | `CardConfig : BaseConfig, IConfigCard, IConfigServer` | `complete`, `cardName`, `cardImage`, `cardImageUrl`, `fractionType`, `rarityType`, `cardType`, `attackType`, `attackTargetCount`, `attackPattern`, `classType`, `powerPoints`, `strength`, `strengthMod`, `accuracy`, `spellBlock`, `criticalChance`, `criticalDamage`, `antiCriticalChance`, `antiCriticalDamage`, `maxResurrectionCount`, `unlockTime`, `newTime`, `sources`, `tags`, `attackAbility`, `passiveAbility1`, `passiveAbility2`, `leaderAbility`, `ascensionInfo` |
| `CardsConfigs.cs` | `CardsConfigs : BaseConfig, IConfigCards, IAutoConfigurable` | `cardsConfigs` |
| `CardAbilityConfig.cs` | `CardAbilityConfig : BaseConfig, IConfigCardAbility` | `abilitiesObjects` |
| `CardUpgradeConfig.cs` | `CardUpgradeConfig : BaseConfig, IConfigCardUpgrade, IAutoConfigurable, ISerializationCallbackReceiver` | `cardLevelExp`, `levelUpSacrificePrices`, `levelUpSacrificeExp`, `levelUpSacrificeExpMultByLevel`, `evolveSacrificePrices`, `abilityUpgradeSacrificePrices`, `ascensionPrices`, `soulCraftPrices`, `evolveClassPointsBonuses`, `_obscuredLevelUpSacrificePrices`, `_obscuredEvolveSacrificePrices`, `_obscuredAbilityUpgradeSacrificePrices`, `_evolveClassPointsBonuses`, `brewIndex`, `_cardMaxLevel` |
| `CardUpgradeConfigRaw.cs` | `CardUpgradeConfigRaw : CardUpgradeConfig` | `ascensionPricesRaw` |
| `CampaignChapter.cs` | `CampaignChapter : BaseConfig, IConfigCampaignChapter` | `complete`, `background`, `imageMapID`, `chapterBannerID`, `levelsID` |
| `CampaignConfig.cs` | `CampaignConfig : BaseConfig, IConfigCampaign, IAutoConfigurable` | `onlyNextVictoryBtn`, `chapters`, `chaptersPositions`, `dotsPositions`, `items`, `campaignStages`, `_stagesById` |
| `CampaignStage.cs` | `CampaignStage : BaseConfig, IConfigCampaignStage` | `stageID`, `randomPosition`, `powerDifferenceExponent`, `stageCardsConfigs`, `cardsForStars2`, `cardsForStars3` |
| `CampaignStages.cs` | `CampaignStages : ICampaignStages` | `stages` |
| `StageCardsConfig.cs` | `StageCardsConfig : IStageCardsConfig` | `name`, `level`, `count`, `rank`, `ascension`, `accuracyModifier`, `spellBlockModifier`, `criticalChanceModifier`, `criticalDamageModifier`, `antiCriticalChanceModifier`, `antiCriticalDamageModifier`, `isLeader`, `godDeckPosition` |
| `ConfigDecks.cs` | `ConfigDecks : BaseConfig, IConfigDecks, IConfigServer` | `decks`, `isGodDeckFull` |
| `DataDeckDefault.cs` | `DataDeckDefault : IDataDeckDefault` | `deckId`, `startCards`, `leaderId` |

## Selected enum declarations

Names below are declarations only. `Count` and `None` are included when present; the list does not establish usable values, order of operations, formulas, or which categories are active. Explicit assignments, when present, are preserved verbatim. `ConfigEnums.cs` is only **partially reviewed** in this pass because it also contains many other unrelated enums.

- **GameMode** (8): `None = 0`, `Campaign = 1`, `Dungeon = 2`, `Arena = 3`, `Tower = 4`, `GuildBoss = 5`, `GuildWar = 6`, `GuildWarGods = 7`.
- **Difficult** (5): `Normal = 0`, `Hard = 1`, `Brutal = 2`, `Nightmare = 3`, `Count = 4`.
- **BattleTeamType** (2): `Ally = 0`, `Enemy = 1`.
- **CardTypes** (8): `None = -1`, `Unit = 0`, `Hero = 1`, `Boss = 2`, `DungeonBoss = 3`, `GuildBoss = 4`, `God = 5`, `Altar = 6`.
- **AttackTypes** (5): `Melee = 0`, `Ranged = 1`, `Flying = 2`, `Magic = 3`, `Count = 4`.
- **AttackPattern** (6): `Default = 0`, `Cross = 1`, `LineVertical = 2`, `LineHorizontal = 3`, `Random = 4`, `All = 5`.
- **RankType** (7): `None = 0`, `Rank1 = 1`, `Rank2 = 2`, `Rank3 = 3`, `Rank4 = 4`, `Rank5 = 5`, `Rank6 = 6`.
- **RarityType** (6): `None = 0`, `Common = 1`, `Uncommon = 2`, `Rare = 3`, `Epic = 4`, `Legendary = 5`.
- **AbilitySlot** (7): `Unknown = -1`, `Attack = 0`, `Passive1 = 1`, `Passive2 = 2`, `Hero = 3`, `Foil = 4`, `Trait = 5`.
- **AbilityRarityType** (4): `Default = 0`, `Epic = 1`, `Legendary = 2`, `Foil = 3`.
- **AbilityType** (51): `None = 0`, `Attack = 1`, `Buff = 2`, `Debuff = 3`, `Fire = 4`, `Frost = 5`, `Lightning = 6`, `Poison = 7`, `BossShield = 8`, `Damage = 9`, `Destroy = 10`, `Dispel = 11`, `Distribute = 12`, `Evasion = 13`, `Heal = 14`, `Idle = 15`, `ModifyAttackPattern = 16`, `ModifyValue = 17`, `ModifyDuration = 18`, `Piercing = 19`, `Protection = 20`, `Resist = 21`, `Resurrection = 22`, `Shield = 23`, `StatBuff = 24`, `StatDebuff = 25`, `Stealth = 26`, `Summoning = 27`, `SuppressAbility = 28`, `SuppressEffect = 29`, `Transformation = 30`, `Trigger = 31`, `ChainDamage = 32`, `StatEffect = 33`, `DamageMultiplier = 34`, `ForceMelee = 35`, `ChangeControl = 36`, `Focus = 37`, `LimitEffectValue = 38`, `PhaseOut = 39`, `Trample = 40`, `ChargeAltar = 41`, `ModifyAltarDamage = 42`, `ActiveHeal = 43`, `WarriorSecondWind = 44`, `TankArmor = 45`, `MageLuck = 46`, `SupportBuff = 47`, `SupportPurify = 48`, `SupportParry = 49`, `RogueDagger = 50`.
- **AbilityTriggerType** (41): `None = 0`, `Static = 1`, `Spawn = 2`, `Death = 3`, `BeforeAttack = 4`, `Attack = 5`, `BeforeDefend = 6`, `Defend = 7`, `Kill = 8`, `Turn = 9`, `EnemyTurn = 10`, `OnCardSpawn = 11`, `OnCardDeath = 12`, `InflictDamage = 13`, `TakeDamage = 14`, `OnCardDamage = 15`, `OnCreate = 16`, `AfterAttack = 17`, `AfterDefend = 18`, `OnTransformation = 19`, `OnDistribute = 20`, `BeforeGiftCards = 21`, `OnPhaseIn = 22`, `GuildBossActivation1 = 23`, `GuildBossActivation2 = 24`, `InflictDamageOverflow = 25`, `TakeDamageOverflow = 26`, `OnCardDamageOverflow = 27`, `OnShieldBreak = 28`, `OnShieldPenetrated = 29`, `OnCardAttack = 30`, `AltarActivation1 = 31`, `Reincarnate = 32`, `OnReincarnate = 33`, `StartBattle = 34`, `AfterAllyAltarActivation = 35`, `AfterEnemyAltarActivation = 36`, `AltarActivation2 = 37`, `StartTurn = 38`, `StartEnemyTurn = 39`, `OnCardParry = 40`.
- **AbilityDurationType** (4): `Turn = 0`, `AfterTurnTriggers = 1`, `EnemyTurn = 2`, `AfterEnemyTurnTriggers = 3`.
- **AbilityTargetType** (16): `None = 0`, `Self = 1`, `Source = 2`, `Allies = 3`, `OtherAllies = 4`, `Enemies = 5`, `All = 6`, `AllOthers = 7`, `OthersEnemies = 8`, `OwnAltar = 9`, `EnemyAltar = 10`, `SelfNeighbors = 11`, `SelfNeighborsExclusive = 12`, `SourceNeighbors = 13`, `SourceNeighborsExclusive = 14`, `Anything = 15`.
- **AbilityTargetFilterType** (7): `None = 0`, `Target = 1`, `Targets = 2`, `NotTarget = 3`, `NotTargets = 4`, `TargetNeighbors = 5`, `TargetNeighborsExclusive = 6`.
- **AbilityTargetPriorityMode** (11): `Random = 0`, `HighestMaxStrength = 1`, `LowestMaxStrength = 2`, `HighestCurrentStrength = 3`, `LowestCurrentStrength = 4`, `HighestModifiedStrength = 5`, `LowestModifiedStrength = 6`, `HighestHealth = 7`, `LowestHealth = 8`, `HighestCardPower = 9`, `LowestCardPower = 10`.
- **AbilityEffectQualityType** (4): `None = 0`, `Neutral = 1`, `Positive = 2`, `Negative = 3`.
- **AbilityValueType** (18): `None = 0`, `TargetPower = 1`, `TargetCurrentPower = 2`, `SourcePower = 3`, `SourceCurrentPower = 4`, `TriggerValue = 5`, `OwnerPower = 6`, `OwnerCurrentPower = 7`, `TargetModifiedPower = 8`, `SourceModifiedPower = 9`, `OwnerModifiedPower = 10`, `InheritOwnerStats = 11`, `InheritTargetStats = 12`, `InheritSourceStats = 13`, `TriggerTargetMaxPower = 14`, `TriggerTargetCurrentPower = 15`, `TriggerTargetModifiedPower = 16`, `InheritTriggerTargetStats = 17`.
- **AbilityStatsType** (9): `None = 0`, `Accuracy = 1`, `SpellBlock = 2`, `CriticalChance = 3`, `CriticalDamage = 4`, `Strength = 5`, `StrengthPercentage = 6`, `AntiCriticalChance = 7`, `AntiCriticalDamage = 8`.
- **AbilitySummonSource** (4): `Card = 0`, `Owner = 1`, `Source = 2`, `Target = 3`.
- **AbilitySkillsInheritSource** (4): `None = 0`, `Owner = 1`, `Source = 2`, `Target = 3`.
- **TransformMode** (4): `Self = 0`, `Source = 1`, `Target = 2`, `Card = 3`.
- **CardClassType** (6): `None = 0`, `Tank = 1`, `Mage = 2`, `Warrior = 3`, `Support = 4`, `Rogue = 5`.
- **BattleCardStateType** (17): `Unknown = 0`, `Spawn = 1`, `InFight = 2`, `Dying = 3`, `InGrave = 4`, `Died = 5`, `Dead = 6`, `Summoning = 7`, `Transformation = 8`, `ChangeControl = 9`, `InDeck = 10`, `OnDesk = 11`, `OnCache = 12`, `Ready = 13`, `AdResurrect = 14`, `GodPhaseOut = 15`, `SecondWind = 16`.

## Unresolved questions and next review

1. Which actual serialized configuration values exist for specific cards, ability levels and campaign stages? Code fields and enum names alone do not answer this. Data exports and their source provenance must be mapped during the remaining code/data work, not assumed from stubbed getters.
2. How are target filters and tags combined? Are target lists snapshotted? How do priority, count, chance, limits and duration interact? The declarations cannot establish this.
3. How are rank, ascension and upgrade costs calculated? Which caps come from other configuration or remote state? No formula was reconstructed here.
4. Continue through remaining `BlackDeck.Config` types, their matching `IConfig*` interfaces, data deserializers and relevant `BlackDeck.Feature`/`BlackDeck.Data` code. Then map duplicate C# exports, ISIL, dump and other source groups; review third-party and generated code without conflating it with first-party rules.
5. The earlier plan to defer assets was superseded by the user: study images, sound, models, fonts, UI assets and other resources alongside code. Avoid copying artwork or branding; retain original identity.
