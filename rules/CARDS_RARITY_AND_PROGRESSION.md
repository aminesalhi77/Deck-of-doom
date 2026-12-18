# Deck of Doom — cards, rarity and progression

## Status and evidence

This is a detailed design/research companion to `../GAME_RULES.md`, not a claim that every system exists. **Project target** means an existing desired rule; **reference observation** means an exported declaration, not necessarily runtime behavior; **open** means an unverified rule or a project decision still to make. Reference paths and the deeper cross-check are in `../reference-research/CARD_PROGRESSION_EQUIPMENT_DEEP_DIVE.md`. The pinned snapshot is commit `16d344fad82b741779e8fe5505907d87e524aaca`.

The current project plans levels, rank/stars, ascension, skill upgrades and foil. Numbers in the original rules—including max level = 10 × stars, rarity starting stars, reset on evolution, sacrifice requirements and ascension restrictions—remain **project targets needing validation or an explicit final design decision**. Do not describe them as confirmed Black Deck mechanics.

## 1. Definition, owned instance and battle instance

- **Reference observation:** `IConfigCard` describes shared card-definition properties such as name, faction, rarity, card/attack/class types, Strength-related stats, attack pattern and ability bundles. `IDataModelCard` separately exposes instance ID, config ID, rank, level, XP, ascension, ability levels, equipment and foil level. `IDeckCard` exposes those alongside derived stats, effects and ability-slot queries.
- **Our direction:** an immutable versioned `CardDefinition` describes what a card is. An `OwnedCard` describes one player's copy and has a unique instance ID even if two copies share a definition. A `BattleCard` is temporary state created from a snapshot of an owned instance or enemy definition. A card name or config ID must not be used as its unique instance ID.
- **Invariants:** no two owned instances share an ID; the same owned copy cannot be consumed twice in one transaction; changes to one copy do not alter the definition or a different copy; a transient battle death does not delete a persistent owned card.
- **Open:** whether a card may belong to multiple saved decks and which modes prohibit reuse. Preserve explicit deck memberships and validate before destructive operations.

## 2. Types, rarity, rank and level

- **Reference observation:** current-snapshot `ConfigEnums.RarityType` declares None, Common, Uncommon, Rare, Epic and Legendary; `RankType` declares None and Rank1–Rank6. The instance model stores rank and level separately. This does not establish starting rank per rarity, whether all rank/rarity combinations occur, card drop rates, colors or the user's desired max-level formula.
- **Project target:** rarity tiers as recorded in `GAME_RULES.md` section 3 and card growth through levels and evolving stars. Treat rank/stars as the intended UI concept, but don't equate enum values to displayed star counts until our mapping is defined and tested.
- Rarity, rank, level and ascension should be independently stored concepts. Avoid a formula or save schema that assumes rarity changes when rank increases, or that every rarity has the same cap, unless that is deliberately chosen.
- **Reference observation:** `IConfigCardUpgrade.GetCardMaxLevel(rank, rarityType, capConfig)` accepts all three inputs and level-XP queries take level/rank. This makes a configurable cap possible; it does not contradict or validate any particular 10× rule. Selected lower-level code for max level contains unsupported instructions. A separate level-XP query shows bounded nested-list lookups but does not expose the actual XP table or prove a curve.
- **Open:** starting values, whether max rank differs by card/type, cap modifiers, overflow XP, rank-vs-rarity constraints and rounding. Define these in versioned data and reject negative or out-of-range state.

## 3. Leveling with XP and materials

- **Reference observation:** `IFeatureCardLevelUp` exposes eligible-sacrifice, XP, cost and progress queries and a separate async level-up action. `CardLevelUpRequest` contains target ID, sacrifice-card IDs and resource counts. Data-feature methods also declare campaign/dungeon/after-battle card-XP queries taking battle outcome and card IDs. Those signatures do not prove specific materials, recipient selection, win/loss XP, prices, boost application or formulas.
- **Project target:** XP potions/resources and/or sacrificed cards grant XP. How battle XP works remains optional and undecided.
- **Our transaction requirements:** calculate a preview from current state; validate ownership, positive quantities, eligible materials and sufficient currency; report old/new level, XP, cap and costs; obtain confirmation for consumed cards; revalidate at commit. No partial consumption if the operation is rejected or saving fails. Repeated confirmation must not spend twice.
- **Caps and overflow—open decision:** explicitly choose whether excess XP is discarded, held, refunded or converted when reaching a cap or evolving. Preview and committed result must agree for all boundary values. Do not assume the reference's out parameter named `excessExp` specifies which policy is used.
- Distinguish resource items from real owned cards: selecting 10 XP consumables is not the same operation as selecting 10 card IDs, even if both feed the same preview.

## 4. Evolution / rank-up

- **Project target:** evolve eligible max-level cards using selected materials; the existing rule proposes same-star sacrifices or special food and a reset to level 1. It is not source-confirmed.
- **Reference observation:** `IFeatureCardEvolve` exposes readiness, eligible sacrifices, sacrifice count and price queries. `CardEvolveRequest` includes card IDs and tuples of resource, rarity and amount. `DataFeatureCardEvolve` has matching methods, but the decompiled bodies are stubs and sampled ISIL contains unsupported instructions. The evolution request handler has many unsupported instructions. None establishes exact counts, reset behavior, material eligibility or rank caps.
- **Our required contract:** preview target rank/cap, next level/XP, resulting Strength and abilities, and all costs. Refuse duplicate material IDs, consuming the target, negative amounts, insufficient currency, and unavailable cards. Decide and visibly warn about favorited, equipped, deck-assigned and unique copies; do not silently destroy gear.
- **Open:** whether gear stays equipped, whether ascension/ability/foil/skin state persists, treatment of excess XP, and the source of special food. These require explicit project decisions and tests, not deductions from class names.

## 5. Ascension, class, trait and foil

- **Reference observation:** ascension configuration declares a Strength multiplier and modifiers for accuracy, spell block, critical chance/damage and anti-critical chance/damage. Ascension interfaces expose resource prices and tier-mixing queries. Neither source establishes which cards can ascend, how often, rates or formula composition.
- **Project target:** permanent growth via materials. Existing “once per star” and “Common cannot ascend” are not verified reference rules; confirm or revise before implementation.
- **Reference observation:** `IConfigFoilLevel` has a level, `Power`, critical-chance and critical-damage fields and a rarity-dependent price query; `IConfigFoil` also declares a return-essence calculation. This supports more than a purely cosmetic concept in the data schema, but does not prove the effect of `Power`, formula, eligibility or costs. It does not prove all foil cards grant Strength or any particular critical amount.
- Class, trait, foil and skin-related stat contributions appear as separate properties in `IDeckCard`; this is a data breakdown, not a verified order of operations. Avoid adding power-affecting skin behavior without a deliberate project decision.
- **Our direction:** clearly distinguish permanent stats from cosmetics, disclose costs and effects before confirmation, and design original visuals without displaying unit/hero portraits during the current pass.

## 6. Stat calculation and precision

- **Reference observation:** `IDeckCard` exposes separate base, equipment, skill, trait, skin, Town Hall and arena-related values plus a global multiplier. `DeckCard.UpdateStats()` is stubbed in C#; selected lifted output has many unsupported instructions. Source fields do not reveal whether bonuses are additive/multiplicative, calculation order, caps or rounding.
- **Our direction:** make a single canonical stat calculator for previews, combat snapshots and UI. Specify, in order, base stat, level/rank/ascension contributions, flat additions, percentage buckets, mode-specific adjustments, final clamps and rounding. **The exact order is open**, and changing it later requires data migration/balance review.
- Use deliberate numeric types, bounds and deterministic rounding. Provide an inspectable breakdown and snapshot stats at a clearly defined battle phase. No hidden UI-only calculation may alter damage.

## 7. Current implementation gap

`../scripts/game_state.gd` currently uses fixed card-definition dictionaries keyed by definition IDs, one fixed hero, a fixed starter selection, three fixed artifacts and coins. It does **not** implement owned duplicate card instances, card XP/levels, evolution, ascension, foil, per-slot ability upgrades, or the full planned equipment model. Its equipment stat formula and upgrade prices are project-specific simplified code, not recovered reference equations. Its save method writes directly to a JSON file after in-memory changes; a failure is reported but rollback/atomic replacement is not established. Do not label preview/transaction guarantees above as implemented.

## 8. Required tests before shipping

- Two copies of the same definition upgrade independently; stable IDs survive save/load and deck changes.
- XP just below, at and above each cap; max rank; invalid negative XP; configured cap changes; defined overflow behavior.
- Evolution with insufficient resources, duplicate sacrifice IDs, target among sacrifices, equipped/favorited/deck-assigned/unique cards, last owned copy, max rank and save failure.
- Ascension, foil and skill-upgrade material/cost checks; result previews equal committed values; no double debit on repeated input.
- Stat breakdown matches battle snapshot exactly, with deterministic rounding and no mutation of the immutable card definition.
- Load older/partially corrupt saves without inventing ownership or deleting the only valid copy. Test Godot 4.7 and interrupted writes separately.

## 9. Account-level caps, traits and mastery follow-up

- A separate reference card-level-cap interface exposes current/next cap and a cap-upgrade operation; a Town Hall config has rarity-named bonus-level fields. This adds a potential account-progression axis but still supplies no cap values or formula. Do not assume the previously proposed `10 × stars` rule is the entire cap calculation.
- Trait interfaces expose eligibility, resource prices and sacrifice-related queries; trait-level config names rank/count and multiple bonus fields. These do not establish exact rarity eligibility or costs. If Deck of Doom adopts traits, explicitly test their interaction with rank changes, card copies, gear, stat rounding and any account-level caps.
- See `CARD_ACQUISITION_COLLECTION_AND_MASTERY.md` sections 3–7 for collection, decks, level-cap, trait and foil decisions, including tests and unresolved policies.
