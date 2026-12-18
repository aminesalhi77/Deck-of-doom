# Deck of Doom — card acquisition, collection and advanced progression

## Status and scope

This is a companion to `../GAME_RULES.md`, `CARDS_RARITY_AND_PROGRESSION.md`, `CARD_ABILITIES_AND_EFFECTS.md` and `EQUIPMENT_AND_SETS.md`. It covers **ten related systems**. Reference observations are from declarations in the pinned source commit `16d344fad82b741779e8fe5505907d87e524aaca`; empty/default decompiler bodies do not prove runtime behavior. Features, prices, probabilities, reset schedules, limits and formulas below are **not all verified or implemented**. Our design recommendations are not claims about Black Deck.

Detailed source cross-references and unresolved behavior: `../reference-research/TEN_CARD_SYSTEMS_DEEP_DIVE.md`.

## 1. Summoning and random acquisition

**Reference observation.** `IFeatureSummon` declares summon types, possible cards, rarity-rate queries and price checks, including separate single and ten-item prices. `SummonConfig` declares panel configs, events and a guaranteed-rarity query. `DataSummonItem` contains rarity, card IDs, index/weight data and first-cycle-related fields. These names do not establish actual rates, the meaning of a cycle, whether a guarantee is active, or any particular purchase requirement.

**Project design direction.** Any future random acquisition should identify the eligible pool and display its actual configured probabilities and costs before confirmation. Distinguish a guaranteed outcome from a probability and explain whether a draw can produce a duplicate. If a multi-draw is supported, define whether draws are independent, sequential, or affected by earlier outcomes. Use original names and UI.

**Open.** Exact pools, rates, pity/guarantee rules, free availability, economy and whether this system belongs in the initial offline PC release. Reference ad/in-app fields are not a requirement to add advertising or real-money purchases.

**Tests.** Empty or invalid pools cannot consume a resource; displayed and actual configured pool/version agree; draws are reproducible for a known seed and algorithm; a retry or animation replay cannot award a second result. Statistical tests can detect gross distribution bugs but do not prove exact probabilities.

## 2. Fragments and deterministic acquisition

**Reference observation.** Fragment-summon interfaces expose card-to-shard lookup, count, price and a card-limit query; configuration declares a card ID, shard price, source text and limit field. A fragment request names a card ID. These do not prove exact requirements, whether universal shards substitute, or the behavior at a limit.

**Project direction.** If adopted, identify the target card and exact required fragment type/amount before redemption. On success, debit fragments once and add the resulting owned card through one transaction; clarify whether fragments are earned, converted or purchased. Never imply a deterministic craft is a random draw.

**Open and tests.** Define duplicate redemption, collection-capacity handling, overflow, protected resources, target removal and failed saves. With one fewer fragment than required the operation must be rejected without a partial debit under our proposed safety policy.

## 3. Owned collection and capacity

**Reference observation.** `IFeatureCardCollection` exposes separate hero/unit pool counts and maximums, owned card lookup, deck-membership checks and favorite-card operations. It does not show actual capacities, whether limits can increase, or what happens when rewards arrive at capacity.

**Project direction.** Track each owned copy by stable instance ID; separate card definition, rarity, rank and owned state. Show collection counts and distinguish new, locked, equipped, in-deck and favorite states with readable indicators. Define what a capacity means before enforcing it.

**Open and tests.** Decide reject, defer, overflow storage or another behavior when full; show the player the choice or rule before granting rewards. Two identical copies must remain separate and destroying one must not erase the other. Do not hide a reward or silently delete cards.

## 4. Multiple decks and card membership

**Reference observation.** `IFeatureDecks` declares deck capacity, deck IDs, selected/defense deck changes, copying, leader/card queries and mode-specific deck types. The signature does not reveal capacity, duplicates policy, shared ownership restrictions or exact order.

**Project direction.** Model decks as persistent records of owned instance IDs and a leader designation. Explain legal composition and availability per game mode. A change to a shared owned card should update every deck's displayed statistics without duplicating ownership; validate before starting a battle.

**Open and tests.** Choose whether one copy may be assigned to multiple decks, how frozen/locked decks work, deck-order effects and stale assignments after sacrifice. Copying a deck should copy references/selection, not create duplicate cards. The existing 1-hero/8-unit rule remains a project target, not a verified universal reference rule.

## 5. Level-cap extensions and account progress

**Reference observation.** `IFeatureCardLevelCap` declares current/next cap queries, an upgrade check and an upgrade request. A Town Hall cap config declares epic/legendary bonus-level fields. `GetCardMaxLevel` accepts rank, rarity and cap config. No values, unlock timing, eligibility or final formula are established.

**Project direction.** Keep individual level, rank cap and any account-level cap bonus distinct. Preview the maximum allowed for the actual card and explain the limiting rule. Account progression must not retroactively corrupt a card already above a newly lowered cap; specify migration behavior.

**Open and tests.** Decide whether account-wide caps exist, which rarities qualify, cost and ordering with rank caps. Test just-below/at/above each boundary and after loading saves created with another config version. The current `10 × stars` rule is still a project target requiring validation/finalization.

## 6. Traits and material sacrifices

**Reference observation.** `IFeatureCardTraits` declares support/eligibility, sacrifice count and rank, coin and stardust price queries and a trait-level action. `ConfigTraits` has epic/legendary-named lists; `ConfigTraitLevel` declares card rank/count, currencies, Strength bonus and anti-critical fields. Those declarations do not prove only those rarities qualify, exact costs or stat order.

**Project direction.** If traits are adopted, treat them as a separately versioned progression axis with clear unlocks, previewed stat changes and protected-material checks. Clearly label any permanent stat effect and distinguish it from a cosmetic skin.

**Open and tests.** Decide per-card vs account ownership, level caps, sacrifices, costs, reset/refund and combat effect timing. Test duplicate IDs, target-as-sacrifice, too-low rank, protected cards, insufficient currency and repeated input.

## 7. Foil levels, reset and cosmetics

**Reference observation.** `IFeatureFoil` declares support, upgrade, reset, price and possible-upgrade queries; foil config declares levels, rarity-dependent price and an essence-return query. Foil-level data includes power and critical-related fields. This does not establish actual numerical effects, eligible rarities, reset refund or whether visuals affect gameplay.

**Project direction.** Treat foil cosmetic presentation and any gameplay bonus as separate explicit fields. Preview total price, current/next level and any defined refund before confirmation. Respect reduced motion; static visual distinction must remain readable.

**Open and tests.** Decide whether the project even needs a stat-bearing foil feature; avoid surprising players with a cosmetic purchase that changes power. Test max level, stale preview, insufficient materials, reset twice and save/reload without inventing a reference refund rate.

## 8. Fusion / recipe-based crafting

**Reference observation.** Fusion interfaces expose main/sub recipes, selected card IDs by recipe slot, readiness, limits and timed-event-related queries. `FusionConfigSlots` declares required card ID, level, rank and ascension; `FuseCardConfig` has recipe ID, limit and timing fields. Neither implementation nor actual recipes/times have been verified.

**Project direction.** If fusion is adopted, a recipe must name every prerequisite and exactly what is consumed or produced. Display instance-specific requirements and protect the target, favorites, equipped cards and unique/last copies according to chosen rules. No background timer or limited-time pressure should be invented from field names alone.

**Open and tests.** Decide nested recipe behavior, shared ingredient conflicts, return of equipped items, temporary recipes and save failure. The same owned card cannot fill two recipe slots or be consumed twice; an invalid last ingredient must not partially consume earlier ingredients.

## 9. Auto-equip, comparison and undo

**Reference observation.** Deck auto-equip exposes state, tags, execute and undo calls. Equipment collection exposes auto-equip/undo queries; set config contains weight/tag fields. These signatures do not establish the scoring function, guarantee an optimal loadout, or prove when undo is available.

**Project direction.** If implemented, show candidate changes, whether items move between cards, and the stat/set impact before confirmation. Define the objective and tie-breaking rules; avoid describing a heuristic as mathematically best. Preserve item identity and ownership throughout.

**Open and tests.** Define whether locked/favorited gear is eligible, whether gear may be taken from other saved decks, undo lifetime and invalidation. Undo should restore the exact prior valid state or explain why it cannot; two cards must never own the same item simultaneously.

## 10. Conversion, currencies and safe commits

**Reference observation.** Card-conversion interfaces expose eligible sacrifice cards, conversion amount and price queries; converter configs declare input/output resource types and amounts. Resource interfaces expose count, maximum, regeneration and use operations. Names do not establish conversion rates, refresh behavior or where authority resides.

**Project direction.** All irreversible operations—conversion, summoning, crafting, upgrades and transfers—should validate state and costs at commit, produce one recorded result, and persist safely. Preview values must not be mistaken for a completed transaction. Provide a clear outcome on failure and preserve recoverability.

**Open and tests.** Decide resource caps, overflow and regeneration, offline clock handling, refunds and interrupted writes. Check insufficient resources, negative/oversized quantities, retry/double-click, stale preview, invalid/duplicate items, corrupted saves and backup recovery. The current direct JSON save does not yet demonstrate transactional rollback.

## Implementation order and boundaries

1. Stable owned-card/item IDs and versioned save migration.
2. Definition/instance separation and a single derived-stat calculator.
3. A validated, recoverable transaction layer for resources, items and card changes.
4. Card XP/rank/skill progression with explicit tables and tests.
5. Typed equipment, set eligibility and upgrade previews.
6. Optional acquisition/fragment/fusion/trait/foil systems only after their rules and economy are chosen; do not promise unimplemented modes.

PC first at 1920×1080, Godot 4.7 target; a distinct phone layout later. Unit/hero portrait display remains deferred at the user's direction. Original assets and identity only.
