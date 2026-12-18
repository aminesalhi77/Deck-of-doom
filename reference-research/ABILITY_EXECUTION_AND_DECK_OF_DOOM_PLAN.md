# Part 2: ability execution and application to Deck of Doom

Reference revision: `16d344fad82b741779e8fe5505907d87e524aaca`. This pass individually reviewed the C# interfaces and selected class declarations for abilities, effects, triggers, delivery and state, plus selected ISIL method sections. **It does not reconstruct the full battle sequence, per-card skills, damage formula, trigger order or actual effect duration rules.** The exported C# implementations mostly have empty/default-return bodies; those are decompiler artifacts, not real gameplay behavior. `[Declaration]` indicates a type/method/field, `[ISIL observation]` a narrowly interpreted instruction sequence, and `[Project]` an original Deck of Doom proposal.

## 1. The reference separates definitions, ability instances and effects

1. `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IConfigAbilityBase.cs` describes configuration such as type, triggers, targets, count, tags, limits, duration, chance, source of value and effect quality. The configured value, interpretation and interaction with other effects are not established by the signature.
2. `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IBattleCardAbilityBase.cs` and `unity-scripts/BlackDeck.Battle/BlackDeck/Battle/BattleCardAbilityBase.cs` expose an owner, source, config, GUID, turns, trigger types, limit/chance queries and `GenerateEffect(targetCard, triggerValue, triggerType, triggerCards)`. This supports an ability-instance concept with contextual effect generation, not an established sequence of checks.
3. `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IBattleCardEffect.cs` and `unity-scripts/BlackDeck.Battle/BlackDeck/Battle/BattleCardEffect.cs` describe an effect with GUID, owner, source, target, ability, triggering event/cards, value, duration, pause and suppression fields. `SourceOrigin` and `TargetOrigin` are also exposed. Similar names do not prove these references always differ or establish their lifetime.
4. `[Declaration]` `unity-scripts/BlackDeck/BlackDeck/IBattleCardState.cs` exposes effects, abilities, current/max/modified Strength, state changes, effect application, damage and death/resurrection-related methods. Exact damage, target, death and revival algorithms remain unknown.

**Why this matters for our game:** an ability definition is shared data; a particular card's ability state and the temporary effects it creates must not be the same mutable object. A heal triggered by one card but sourced from another needs explicit event and ownership context. This is our architecture inference, not proof of reference sequencing.

## 2. Reference event and delivery entry points

- `[Declaration]` `IBattleLogicsTrigger.cs` exposes `PreExecuteTrigger`, `ExecuteTrigger`, and hooks for spawn, start-battle, damage, parry, shield-break/penetration, transformation, death, phase-in, reincarnation and chain damage. `BattleLogicsTrigger.cs` additionally declares `GenerateEffects`, immediate-execution and ability-usage helpers. Their C# bodies are empty; the existence of `PreExecuteTrigger` and `GenerateEffects` does **not** prove exact call order.
- `[Declaration]` `IBattleLogicsDelivery.cs` and `BattleLogicsDelivery.cs` expose `StartMove`, effect delivery, chain-damage delivery, add-effect and effect-finish operations. A generated async `StartMove` state machine has named locals for target cards, damage to targets/attacker and animation/effect tracking. Those names show structure, not the formula, whether damage is simultaneous, or when callbacks commit it.
- `[Declaration]` `IBattleLogicsFields.cs` exposes `GetTargets`, attack-pattern queries and team/position functions. `IConfigAbilityBase.cs` includes target type/filter/priority, tags and count. This is enough to know targeting is richer than our current forced-front target, but not enough to identify legal targets in any specific situation.
- `[Declaration]` `IBattleWindowAnimation.cs` exposes hit/full callbacks; `IFeatureBattleCard.cs` and `BattleWindowFX.cs` provide status, damage bubble, shield, target and visual-effect hooks. No checked trace proves animation callbacks or visual state determine game resolution.

### What is still unknown

Order of pre-attack/defend effects, chance/accuracy and block checks, how simultaneous damage and retaliation interact, target ordering, the exact damage and healing formulas, when ticks occur, expiration comparison, when death and removal happen, whether effects survive source/target death, and how duplicate effects stack. No per-character configuration or reliable numerical values have been recovered.

## 3. Narrow findings from selected ISIL

Source locations are under `source-code/cpp2il_isil/IsilDump/BlackDeck.Battle/BlackDeck/Battle/`. ISIL is a decompiler representation, not source code; some methods contain `NotImplemented` instructions and indirect calls, and even simple observations should be verified against runtime behavior before being treated as comprehensive game rules.

- `[ISIL observation]` `BattleCardEffect.txt` getter sections map `IsPause`, `Turn` and `Duration` to offsets +112, +116 and +120. Its `TurnCompleted()` section checks the +112 field and, if zero, increments the +116 field; if nonzero it returns. This is consistent with a paused effect not advancing *through that method*, not evidence about when the method is called or whether other code adjusts turn/duration.
- `[ISIL observation]` `ForceUpdateDuration()` writes its argument to +120, consistent with the `Duration` getter. This shows an update path, not why or when duration changes.
- `[ISIL limitation]` `EffectIsEnded()` loads the turn/duration offsets but its comparison and result-setting instructions are marked `NotImplemented`; the actual comparison operator and expiration boundary cannot be safely reconstructed from this ISIL section.
- `[ISIL observation]` `BattleCardAbilityBase.txt` maps the `Turns` getter to +40. In `NextTurn()` the ISIL calls `IsPhaseOut`; if its result is false, it increments +40 and clears other fields, while the field names and semantics of those other offsets are not established by this fragment. We cannot conclude the overall phase-out rule, scheduling, or per-turn limit algorithm.
- `[ISIL observation]` `ChangeTurns()` adds its argument to +40 and calls `ValidateTurns`. Validation internals and bounds remain unresolved. `CheckLimit` and `CheckChanceOnTrigger` include unsupported instructions and indirect calls, so their behavior is not reconstructed.

These findings should guide targeted verification, not be generalized into Deck of Doom as immutable reference rules. In particular, our current effect code counts **remaining** turns; this ISIL uses a tracked `Turn` and `Duration` field. The relationship between those representations and the game's expiry semantics is unknown.

## 4. What our current GDScript actually does

`scripts/battle.gd` is a simple existing ruleset, not reference proof:

- Player front card takes a turn, then enemy front card if battle remains active. Fire and poison each deal 2 at the active card's turn start and decrement their counter; frost consumes one counter and skips the action; lightning suppresses the simple passive while its counter is positive.
- The implemented regeneration passive adds 1 Strength, capped by the recorded maximum, when not silenced. A melee strike uses the two cards' pre-strike strengths for attack/retaliation; ranged gets no retaliation. An elemental hit applies only if the defender survives; same-element immunity and refresh-not-stack are local design choices.
- Death is checked around effects and attacks. When a front unit falls, the next enters; simultaneous hero death favors defeat because of branch order. `player_attack()` combines both sides' actions.
- Effects are stored as a dictionary keyed by element with integer remaining turns. This cannot distinguish independent sources, varied durations, multiple stacks, unique effect IDs, detailed trigger context or suppression provenance.

A rewrite cannot simply replace this with guessed Black Deck behavior. Existing tests protect current semantics and battle UI calls; preserve compatibility while introducing a richer rules engine and migrate deliberately.

## 5. Proposed GDScript execution model — our rules, not reference rules

### Data and boundaries

- **AbilityDefinition:** ID, supported trigger(s), target selector, operation, fixed or explicitly defined value, chance in a documented unit, duration/expiration boundary, stacking policy and presentation key. Reject unsupported combinations at load.
- **AbilityState:** stable owner battle ID, source battle ID, definition ID, cooldown/use counters. Preserve distinct instances where needed.
- **EffectInstance:** ID, effect definition, owner/source/target IDs, causing event ID, captured values or explicit dynamic-value policy, duration/boundary, stack key and suppression state. Require type-safe validation; define exactly what happens when a referenced card no longer exists.
- **BattleEvent:** stable sequence number and action ID; event type, actors/targets, numeric before/after or delta, visual hint and causal parent. Events are output of simulation; visual effects cannot mutate combat state.
- **RNG:** inject and record seed/state per battle. Define ordering of random draws and test replay; presentation never consumes simulation RNG.

### Explicit proposed ordering for an initial project ruleset

This is a **project decision** to validate in tests, not a reconstructed Black Deck pipeline:

1. Validate command, phase, actor/target IDs and current legal targets against a state revision. Reject invalid/stale/duplicate commands before mutation.
2. Capture action context; enqueue a `before_action` event. Resolve matching trigger work in a documented deterministic order: stable priority, then owner/ability ID, then target order. A trigger creates work items, not recursive uncontrolled calls.
3. Resolve the main action according to our chosen damage rule, produce events with pre/post values, and queue related triggers. Check death at a documented boundary; do not silently choose reference simultaneous-death semantics.
4. Drain the bounded trigger queue; revalidate each target at the moment our rules specify. Detect overflow/cycles and fail the resolution safely. If an error can arise after mutation, stage changes on a copy or implement and test rollback before committing anything.
5. Process duration ticks only at named boundaries; evaluate expiry using explicitly defined rules and emit removal events. Counters, stack/refresh/replace and suppression policies must be defined per effect.
6. Check victory/defeat with mode-specific rules, commit one consistent result, then let the UI animate the event list. Skip/fast-forward/pause changes playback, never damage, reward or RNG.

The initial ordering is a design candidate; exact priority and winner rules must be agreed and documented before implementation. Treat old rules as a compatibility ruleset until the new one has matching UI, tests and migration.

### Concrete original worked example (not a Black Deck character)

An original construct's `brace` passive could trigger at the beginning of its own team's turn, target itself and add a shield for one defined expiration boundary. Before implementing, specify whether shield replaces/adds, its amount/cap, whether it works when dead or silenced, and when it expires. A transparent test can start with a shield of 0, enqueue a turn event, assert exactly one grant and expiry at the chosen boundary, and assert that replaying the same accepted command cannot grant twice. These are proposed semantics, not claims about the reference golem or tank abilities.

### Presentation

For the current pass use empty card frames, symbols, readable floating values and original glow/particle effects; no unit/hero portraits. Emit separate cues for trigger, impact, shield, damage and expiry. Provide reduced motion, reduced flashes and non-color indicators; ensure changing playback speed or leaving a scene cancels visual callbacks without reapplying effects.

## 6. Tests and migration gates

1. **Compatibility:** capture existing fire/poison/frost/lightning/regeneration behaviors with deterministic tests before refactoring; avoid introducing new balance silently.
2. **Identity/context:** two copies of one ability keep independent counters; owner/source/target/trigger target are preserved correctly even after transformation or death according to our documented rules.
3. **Targeting:** zero/one/multiple targets, stale/dead IDs, same-team restrictions, stable order, and deterministic random targets with fixed seed.
4. **Lifecycle:** paused effect, remaining duration boundary, refresh vs stack vs replace, remove-on-death, multiple effects of same type, suppression and restoration according to each chosen rule. Compare the reference pause/turn ISIL only where relevant; it does not supply our full expiry policy.
5. **Combat correctness:** shield and damage interaction, zero/overkill, heal caps, retaliation, simultaneous deaths and special modes. Expected values come from our own explicit rules, not invented reference constants.
6. **Queue safety:** self-trigger and two-effect loops, maximum work, failure halfway, cancellation and rollback. No partial state should be committed if resolution is rejected.
7. **Replay/UI:** same snapshot, seed and commands yield identical events/final state; duplicate/late input, skip, double callbacks and view destruction cannot produce a second application.
8. **Validation:** run current and new tests on Godot 4.7; graphical animation, accessibility and input need separate desktop testing. No gameplay code or Godot tests were run in this research pass.

## 7. Next reference investigation

- Trace `BattleLogicsTrigger.GenerateEffects` and effect delivery via supported ISIL or dependable runtime instrumentation; compare explicit event timelines, not just method names.
- Locate real serialized character ability records (Part 1 remains open), then connect specific ability configs to actual cards, targets, values and visual assets.
- Investigate `BattleCardState.EffectTurnCompleted` call sites and `EffectIsEnded` using another reliable representation or gameplay; resolve tick boundaries rather than extrapolating from pause behavior.
- Inspect shield/damage/resurrection and mode-specific paths with reproducible examples before claiming formulas or copying mechanics.
- Continue original GDScript design and tests in parallel; do not wait for a complete reference roster to make safe architectural progress.
