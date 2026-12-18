# Data-layer progression — focused signature review

Reference commit `16d344fad82b741779e8fe5505907d87e524aaca`. Seven data-feature files were examined for top-level signatures, fields and identifiable shallow method bodies. The latter are empty, default returns or enum placeholders; nested method bodies and lower-level implementations are not reconstructed. Signature names and parameter types identify possible responsibilities, not confirmed calculations.

- `DataFeatureCardEvolve` declares readiness, sacrifice count, evolution-price and price-resource queries. Two sampled feature-layer ISIL routines make named calls to matching methods in this type; its own C# bodies do not establish the answers.
- `DataFeatureCardLevelUp` declares sacrifice XP, resource XP, cost and separate campaign/dungeon/after-battle card-XP progress queries that accept win state and cards. This suggests post-battle XP is modeled, but does not prove recipients, whether a win is required, boost behavior or formula.
- `DataFeatureCardAbilityUpgrade` declares upgradeable slots, count, costs and an ability-card helper. Slot eligibility and prices remain unknown.
- `DataFeatureCardCollection` declares card construction and retrieval, unit/hero pool counts, card-model conversion and stage/guild-boss variants. Default parameter values in a method declaration are not necessarily actual configured starter values.
- `DataFeatureDecks` declares free pool slots, deck power, card and leader lookup and tag-matching helpers. `DataFeatureResources` declares rank-dependent resource maxima and regeneration time. `DataFeatureCardsStats` declares base-Strength and deck-power calculations; their exported bodies cannot supply a formula.

## Observed top-level method signatures

Paths below are relative to `unity-scripts/BlackDeck.Data/BlackDeck/Data/`; constructors and property getters are not included. Long signatures are preserved.

### `DataFeatureCardEvolve.cs`

```csharp
public bool IsCardReadyToEvolve(IDeckCard card)
public IEvolveCard GetEvolveCard(ConfigEnums.ResourceType resourceType, int rarity, int amount)
public ConfigEnums.ResourceType GetEvolvePriceResourceType()
public int GetSacrificeCountForEvolve(IDeckCard card)
public bool CheckEvolvePrice(IDeckCard card)
public int GetEvolvePrice(IDeckCard card)
```

### `DataFeatureCardLevelUp.cs`

```csharp
internal override void OnInitialize(IDataContext context)
public IExpCard GetExpCard(ConfigEnums.ResourceType resource, int amount)
public int GetExpFromSacrificeCard(IDeckCard upgradeCard, ICardBase sacrificeCard)
public int GetExpFromSacrificeResource(IDeckCard upgradeCard, ConfigEnums.ResourceType resource)
public ConfigEnums.ResourceType GetLevelUpPriceResourceType()
public int GetLevelUpPrice(IDeckCard card, IReadOnlyList<ICardBase> sacrificeCards)
public Dictionary<string, ICardLevelProgress> GetCardExpForCampaignStage(int level, int difficulty, bool isWin, IReadOnlyList<string> cards, IGameTime gameTime, int countExpBunus = 1)
public Dictionary<string, ICardLevelProgress> GetCardExpForDungeonStage(string eventId, int level, bool isWin, IReadOnlyList<string> cards, IGameTime gameTime, int countExpBunus = 1)
public Dictionary<string, ICardLevelProgress> GetCardExpForAfterBattle(IDataCardUpgradeAfterBattleConfig upgradeAfterBattle, IGameTime gameTime, bool isWin, IReadOnlyList<string> cards)
public ICardLevelProgress GetCardLevelProgress(int totalExp, IDeckCard card)
public ICardLevelProgress GetCardLevelProgress(IDeckCard card, int craftedExp)
public int GetCardTotalExp(IDeckCard card)
private int ExpSum(IDeckCard card, int level)
private bool IsXpBoost(IGameTime time)
```

### `DataFeatureCardAbilityUpgrade.cs`

```csharp
public IAbilityCard GetAbilityCard(ConfigEnums.ResourceType resourceType, int rarity, int amount, bool isMergeResource)
public int GetCardAbilityUpgradeCountAvailable(IDeckCard card)
public int GetCardAbilityUpgradeCountAvailableForSlot(ConfigEnums.AbilitySlot slot, IDeckCard card)
public int GetAbilityUpgradePrice(IDeckCard card, int sacrificeCount)
public bool CheckAbilityUpgradePrice(IDeckCard card, int sacrificeCount)
public List<int> GetAbilityUpgradableSlots(IDeckCard card)
public ConfigEnums.ResourceType GetAbilityUpgradePriceResourceType()
```

### `DataFeatureCardCollection.cs`

```csharp
internal override void OnInitialize(IDataContext context)
public void SetCards(IReadOnlyList<IDeckCard> cards)
public IDeckCard GetCard(string cardId)
public List<IDeckCard> GetCards(IEnumerable<string> cardIds)
public IExpCard GetResourceCard(ConfigEnums.ResourceType resourceType, int amount, bool isMergeResource = false)
public IDeckCard CreateDeckCard(IStageCardsConfig inCard)
public IDeckCard CreateDeckCardGuildBoss(IStageCardsConfig inCard, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Enemy)
public IDeckCard CreateDeckCardGods(string name, bool isNotCollected, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Ally)
public IDeckCard CreateMaxDeckCardGods(string name, bool isNotCollected)
public IDeckCard CreateDeckCard(string name, int rank = 1, int level = 1, int exp = 0, int ascension = 0, IReadOnlyList<int> abilityLevels = null, IReadOnlyList<IDataModelEquipment> equipments = null, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Ally, bool inCage = false, int foilLevel = 0, bool isSupportFoil = true, IDataModelArenaPlayer arenaPlayer = null, string cardId = "", int traitLevel = 0, string? skinId = null)
public IDeckCard CreateDeckCardGods(IDeckCard inCard, bool isNotCollected)
public IDeckCard GetDeckCard(IDataModelCard dataDeckCard, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Ally, IDataModelArenaPlayer arenaPlayer = null, bool inCage = false, IStageCardsConfig stageCardConfig = null, bool isSupportFoil = true, bool isDead = false, bool isNotCollected = false, int traitLevel = 0, string? skinId = null)
private DataDeckCardLocal GetDeckCardLocal(string configId, int rank = 1, int level = 1, int exp = 0, int ascension = 0, IReadOnlyList<int> abilityLevels = null, IReadOnlyList<IDataModelEquipment> equipments = null, int foilLevel = 0, string cardId = "")
public IDeckCard CreateDeckCard(IDataModelCard dataDeckCard, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Ally, IDataModelArenaPlayer arenaPlayer = null, bool isDead = false)
public IDeckCard CreateDeckCard(IDeckCard inCard)
public IReadOnlyList<IDeckCard> CreateDeckCards(IReadOnlyList<IDataModelCard> dataDeckCards, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Enemy, IDataModelArenaPlayer arenaPlayer = null)
public IReadOnlyList<IDeckCard> CreateDeckCardsGods(IReadOnlyList<IDataModelCard> dataDeckCards, bool isNotCollected, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Enemy, IDataModelArenaPlayer arenaPlayer = null)
public IDeckCard CreateDeckCardGods(IDataModelCard dataDeckCard, bool isNotCollected, ConfigEnums.BattleTeamType team = ConfigEnums.BattleTeamType.Ally, IDataModelArenaPlayer arenaPlayer = null)
```

### `DataFeatureDecks.cs`

```csharp
internal override void OnInitialize(IDataContext context)
public int GetFreeUnitsSlots()
public int GetFreeHeroSlots()
public BigNumber GetDeckPower(string deckId)
public IReadOnlyList<IDeckCard> GetDeckCards(string deckId, IReadOnlyList<string> availableCardTags = null)
public IDeckCard GetDeckLeaderCard(string deckId, IReadOnlyList<string> availableCardTags = null)
public bool IsCardMatchingTag(IDeckCard card, IReadOnlyList<string> tags)
private List<IDeckCard> GetCardsMatchingTag(IEnumerable<IDeckCard> cards, IReadOnlyList<string> tags)
```

### `DataFeatureResources.cs`

```csharp
internal override void OnInitialize(IDataContext context)
public int GetResourceMaxValue(int rank, ConfigEnums.ResourceType resourceType)
public int GetResourceRegenTime(ConfigEnums.ResourceType resourceType)
```

### `DataFeatureCardsStats.cs`

```csharp
private float ModifiedLevel(IDeckCard card, int level)
private float MinLevelUpgrade(int configStrength)
public BigNumber BaseStrength(int configStrength, IDeckCard card, int level)
public BigNumber GetDeckPower(IEnumerable<IDeckCard> cards, bool includeTransformation = false)
public BigNumber RecalculateDeckPower(ref List<IDeckCard> cards)
```

## Follow-up

Trace data-feature implementations in other exports and relevant player/config models; treat unsupported ISIL instructions as unresolved. Analyze post-battle reward transaction and card-XP processing separately before adopting numeric rules.
