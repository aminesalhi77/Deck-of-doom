# Deck of Doom — card abilities and effects

## 1. Scope and source confidence

This document expands `../GAME_RULES.md` sections 2, 4, 10 and 14. Reference observations come from the pinned `16d344fad82b741779e8fe5505907d87e524aaca` source, especially `IConfigAbilityBase`, `IAbilitiesObjects`, `CardConfig`, `BattleCardAbilityBase`, `BattleCardEffect` and `BattleLogicsTrigger`. Their declarations are informative but the exported C# logic is mostly stubbed. They do not establish exact trigger order, probability or effect formulas. See `../reference-research/CARD_PROGRESSION_EQUIPMENT_DEEP_DIVE.md` for evidence and open questions.

## 2. Definitions, ability slots and owned levels

- **Reference observation:** a card definition declares attack, two passive and leader ability lists; `ConfigEnums.AbilitySlot` also names Unknown, Attack, Passive1, Passive2, Hero, Foil and Trait. A level/ascension bundle (`IAbilitiesObjects`) holds level, ascension and a list of ability definitions. `IDeckCard` exposes ability lookup and an ability level by slot. This does not prove every card has all those slots, that all ability slots are visible, or how bundles unlock and replace each other.
- **Reference observation:** a short lifted `DeckCard.GetAbilitiesBySlot` method performs a dictionary lookup; no slot-to-index mapping, missing-key policy or upgrade rule can be inferred just from that snippet.
- **Our direction:** separate an immutable `AbilityDefinition` from a card instance's learned slot/level and from each temporary `EffectInstance`. Define slot eligibility, unlock thresholds, upgrade path and which level bundle is active in versioned data. Identical definitions used by different cards must not share mutable counters.
- **Open:** skill-level caps, prerequisites, rarity-dependent slots, ascension gating and how duplicates/tomes substitute. Existing `GAME_RULES.md` skill-upgrade material rules are targets, not verified reference facts.

## 3. Trigger context and effect ownership

- **Reference observation:** base configuration exposes trigger categories, chance, use-accuracy/check-on-trigger flags, target settings, turn/trigger/use limits, duration category, value type, suppression-related fields and death-removal flag. The battle effect interface distinguishes owner, source, target and trigger context. These names do not establish actual sequencing.
- **Our design requirement:** every resolution event must identify action, source, owner, target, triggering event, relevant team and a stable event/effect ID. Clearly define who owns an effect if control changes, the source dies or a card transforms.
- Define for each trigger whether it can fire once per action, turn or battle, when its counter resets, whether the same event can trigger it again, and what happens if its source becomes invalid. Do not treat `0` as unlimited or disabled until our data schema explicitly defines it.
- Bounded queue/depth and duplicate-event guards are required for chains, retaliation and death triggers. When the bound is reached, expose a deterministic diagnostic; do not silently create an infinite visual or logic loop.

## 4. Targets, chance and values

- **Reference observation:** target types, filters, tags, priority, count and several value-source categories are separately named. The declarations do not show whether filters run before priority, if tags are AND/OR, whether targets are snapshotted, or when chance is evaluated.
- **Our design requirement:** specify eligible target zone/team, self inclusion, target count, filter order, priority/tie policy, whether dead/stealthed/protected cards are eligible, and behavior if fewer legal targets exist. Describe each ability in player-facing text and use the same evaluator for UI preview, AI and execution.
- Define chance in one canonical probability representation. Give randomness a controlled seed/state; preview must not consume it. Define whether accuracy/resistance affects chance, effect value or both before implementing it. Include 0%, 100%, caps and rounding in tests.
- Define each value source and whether it is read at trigger, target selection or application. If the source changes Strength or dies before the effect is resolved, the result must follow a documented snapshot policy.

## 5. Duration, stacking and removal

- **Reference observation:** effect config includes duration, duration type and remove-on-death; battle effect/state interfaces expose active/suppressed statuses. There is insufficient evidence for the actual tick point, stack/refresh semantics or effect persistence.
- **Project targets:** frost prevents acting, fire and poison apply damage over time, lightning suppresses passive skills, and a card carrying an element is immune to the same effect. These are existing project rules, **not verified reference behavior**. Numbers in the present simplified battle script are implementation choices, not final balance.
- **Open decisions:** whether duration counts the application turn, start/end of owner/enemy turns, skips, overlapping effects, immunity versus resistance, refresh versus additive stacks, dispel priority and source death. Specify each status rather than assuming one universal policy.
- Every visible status needs a stable icon or shape, remaining duration where meaningful, text description and non-color-only feedback. Do not let visual effect cancellation remove gameplay state.

## 6. Special effects and complex transitions

- Summoning configuration names source, count, side, deck permission and skill inheritance; transformation names mode, new card and optional inheritance of skills, damage and effects; resurrection has a turn-related field; control-changing config has exchange/deck flags. Exact runtime behavior is unverified.
- Before adopting any, write policies for full boards, team ownership, unique instance identity, replacement, event ordering, effect retention and terminal-state checks. If an action cannot complete, define whether it fails entirely or partially and whether costs/counters are consumed.
- Keep these mechanics out of the initial card set until their deterministic interactions have tests; naming an effect in config is not implementing it.

## 7. Minimum test matrix

1. Two identical owned cards have independent ability levels, counters and effect instances.
2. Test every trigger on both teams, with zero, one and multiple eligible targets; include filtered, immune, suppressed and removed targets.
3. Verify consistent results for same seed and command stream, including previews, AI and accelerated/reduced-motion playback.
4. Test durations at application/tick/expiry boundaries; refresh, stacking and dispel follow the specific written rule.
5. Test effect source death, simultaneous deaths, control changes and transform/revive with explicit expected event ordering.
6. Guard recursive chains and duplicate callback delivery; state and costs change once, never once per animation replay.
7. Verify tooltips match actual configured values and remain readable without portraits; test the PC presentation in Godot 4.7.

## 8. Acquisition and upgrade interaction

- A newly obtained card must start with an explicitly configured ability-slot/level state; summon rarity or the number of displayed stars is not itself sufficient to infer its skills. Two duplicate cards can have independently upgraded ability levels.
- Any fusion/evolution/trait operation must explicitly define whether the output retains, resets, inherits or replaces ability levels and temporary effects. The reference declarations inspected do not determine that policy.
- If a rarity pool, fragment redemption or crafting operation is previewed, do not roll or modify card ability state during preview. Commit a single valid result and use the same definition version to populate its ability data. See `CARD_ACQUISITION_COLLECTION_AND_MASTERY.md`.
