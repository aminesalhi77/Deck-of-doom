# C# battle flow: evidence and GDScript implementation plan

Reference revision: `16d344fad82b741779e8fe5505907d87e524aaca` of `game-ref`. Reviewed the C# declarations and sampled implementation bodies exported under `unity-scripts/`, plus sampled the companion `source-code/cpp2il_isil/IsilDump/` files. The original game uses C#/Unity, but these particular exports are decompiled artifacts: many methods are empty or return defaults, and generated async state-machine `MoveNext` bodies are empty. Those placeholders are **not** evidence that the real game does nothing. ISIL contains unresolved calls and unsupported instructions; we have not reconstructed the execution paths. This document is an architectural analysis, not executable pseudocode recovered from the original game.

Paths below are relative to reference root. **[C# declaration]** describes a named field or method, **[sampled stub]** says we checked the exported body, **[project design]** is our own decision, and **[unknown]** means we need stronger evidence. No upstream code or artwork is to be copied.

## 1. Battle responsibilities visible in C#

| Area | Evidence | What it supports, and what it does not |
|---|---|---|
| Battle controller | `unity-scripts/BlackDeck/BlackDeck/IBattleLogics.cs`; `unity-scripts/BlackDeck.Battle/BlackDeck/Battle/BattleLogics.cs` | **[C# declaration]** Holds battle status, turn counters, teams, AI, field, triggers, delivery, autoplay, wait and move entry points. Does not reveal their call sequence. |
| Field and positions | `unity-scripts/BlackDeck/BlackDeck/IBattleLogicsFields.cs`; `unity-scripts/BlackDeck.Battle/BlackDeck/Battle/BattleLogicsFields.cs`; `BattleCardArray2D.cs` in the latter directory | **[C# declaration]** Distinguishes cards on desk, deck, cache, killed, started cards and free positions, and has position structures, placement and pattern queries. Does not prove every list is a disjoint zone or describe a particular grid. |
| Card identity/state | `unity-scripts/BlackDeck/BlackDeck/IBattleCard.cs`, `IBattleCardState.cs` | **[C# declaration]** A battle card has deck-card/config references, battle identifiers, slot ID and mutable battle state. State names abilities, effects, strength and many flags. Ownership, lifetime and exact ID uniqueness need validation. |
| Candidate moves | `unity-scripts/BlackDeck/BlackDeck/IBattleLogicsAI.cs`, `IBattleMoveResult.cs` | **[C# declaration]** AI takes team and turn number and exposes all moves/best move; move results carry attacker, target and several balance/result values. Scoring or a full minimax search is not established. |
| Delivery | `unity-scripts/BlackDeck/BlackDeck/IBattleLogicsDelivery.cs`; `unity-scripts/BlackDeck.Battle/BlackDeck/Battle/BattleLogicsDelivery.cs` | **[C# declaration]** Distinct entry points exist for a move, effect delivery and chain damage; the implementation names processing/finish methods. Does not prove damage waits for animation. |
| Triggers/effects | `unity-scripts/BlackDeck/BlackDeck/IBattleLogicsTrigger.cs`, `IBattleCardEffect.cs` | **[C# declaration]** Event hooks and effect context/duration exist. Does not determine trigger precedence, stacking or removal. |
| Presentation/input | `unity-scripts/BlackDeck/BlackDeck/IFeatureBattleCard.cs`, `IBattleWindowLogic.cs`, `IBattleWindowAnimation.cs`; `unity-scripts/BlackDeck.Feature/BlackDeck/Features/FeatureBattleCard.cs` | **[C# declaration]** Card UI tap/press, card placement, attack, impact/full-completion callbacks, autoplay/speed and visual feedback have interfaces. Actual input behavior and timing are unknown. |

## 2. What we can actually trace

### Setup and field allocation

- **[C# declaration]** `IBattleLogics.StartBattle(bool randomTeamFirst = false)` is an entry point; `IBattleLogicsFields.AddCards` accepts a list of `IDeckCard` and a team. `BattleLogics` declares `BattleBeginGiveCards`, `WaitForRedealCards` and mode-specific dealing methods. This supports setup/dealing concepts, not a verified call graph or exact first-team policy.
- **[C# declaration]** `BattleLogicsFields` has `EnemiesCardsByPosition` and `AlliesCardsByPosition`, each a `List<BattleCardArray2D>`, plus `GenerateArray(IReadOnlyList<IRectTransformArray>)`, `GetPositionOnDesk` and `TakeFreePosition`. A `BattleCardArray2D` contains `List<BattleCardArray>`. This strongly supports a structured position representation rather than only the single active card currently implemented in our project. However, nested lists plus model node names do **not** establish fixed dimensions, ordering, free-slot search, or protection rules. The UI transforms are an input to generating the representation; exact coordinates and relationships remain unresolved.
- **[C# declaration]** Field APIs distinguish `GetCardsInDeck`, `GetCardsOnDesk`, `GetCardsOnCache`, `GetRemainingCard`, `GetKilledCards` and `GetCardsStarted`. These could overlap or have specialized lifetimes. Avoid equating each API with a guaranteed exclusive state machine.
- **[sampled stub]** Exported C# method bodies for `BattleLogics.StartBattle` and selected field operations do not reveal placement behavior. The presence of `GiveCardDelay = 150` is a declared constant, but without reliable call sites it is not evidence of universal dealing timing or units in every path.

### Turn and action selection

- **[C# declaration]** The controller has `NextTurn`, `TransferTurn`, `WaitForMoveStarted`, `StartMove(IBattleMoveResult)` and `StartMove(attacker, target)`. The field has `GetCardsByAttackPattern` overloads; utilities have `GetAttackPatternAndTargetCount` and `IsNeedRetaliate`.
- **[C# declaration]** `IBattleLogicsAI.CalculateMoves(team, turnNumber)` exposes `AllMoves` and `BestMove`. `IBattleMoveResult` carries `AttackCard`, `TargetCard`, `Result`, and attacker/target balance differences/results. This indicates an evaluated-move representation; it does not establish what values mean, how they are computed, whether AI sees hidden information or whether a player may choose the same moves.
- **[sampled stub]** `NextTurn` and `TransferTurn` return default; `CalculateMoves`, `OnTapCard` and `OnPressCard` are empty in the exported C#. Generated async state machine bodies are also empty. Consequently their names **cannot** be assembled into a proven turn-flow chart.
- **[unknown]** Human selection sequence, legal targeting, readiness, initial turn and turn-transfer algorithm. **Next evidence:** recover supported calls from ISIL, inspect serialized configs and verify against gameplay footage; do not infer interactions from visual buttons alone.

### Action resolution and presentation

- **[C# declaration]** A second `StartMove(attacker, target)` exists in `IBattleLogicsDelivery`; delivery has `DeliveryEffectStart`, `DeliveryChainDamageEffect` and `AddEffect`. Internal implementation declarations name effect processing/finish, with an `isRetaliate` parameter. The same method names on two interfaces do not prove one calls the other.
- **[C# declaration]** The animation API has `BaseAttack`/`RangedAttack` with `onCompleteHit` and `onCompleteFull`, and projectile APIs with a hit callback. The card presentation API includes HP updates, damage bubbles, active/highlight flags, status icons and turn counts. Their existence is useful presentation guidance, not proof of timing or which events trigger them.
- **[C# declaration]** State exposes death, resurrection and effect-related APIs, while field APIs expose resurrection, summoning, control changes and killed-card queries. **[unknown]** Whether the reference allows replacement immediately, how simultaneous deaths resolve, and whether either leader must be killed for victory.
- **[unknown]** Exact event ordering and whether skips, time scale, leaving battle or UI absence alter resolution. The `isUi` parameter on `IFeatureAutoBattle` is not proof of a deterministic headless combat engine.

## 3. Comparison with our current GDScript

The following is a description of `scripts/battle.gd` at this research pass, not a verified reference rule:

- One front unit per team, then a hero; a dead unit is immediately replaced by the next array entry.
- A player button performs the player action and, if no result, the enemy action. The front card is always the target; ranged avoids retaliation, melee uses the defender's pre-damage strength as retaliation.
- Fire/poison ticks, frost skip, lightning suppression, same-element immunity and refresh-not-stack behavior are hard-coded project choices. Their values and ordering have not been established from the reference.
- Death checks decide simultaneous hero death as defeat because player death is checked first. This needs an explicit product rule, not an accidental claim about the reference.
- Runtime state is dictionaries inside a `RefCounted` object; there are no separate per-battle card identities, multi-position field, declarative ability pipeline or replayable event stream. Existing tests exercise the current rules, not the reference's unverified behavior.

A migration must preserve a playable project and existing saves. The current implementation is not evidence for reference mechanics, and replacing its battle rules without matching UI and tests would break the game.

## 4. Proposed original GDScript design (not recovered reference behavior)

### Explicit boundaries

1. **Definitions:** immutable card/ability/equipment definitions loaded through a validated catalog. A definition ID is not the same as an owned-instance ID or battle-instance ID.
2. **Owned collection:** persistent card instances with progression and equipment; do not mutate save data merely by starting a fight.
3. **Battle setup:** copy a validated roster into battle snapshots; supply mode rules, formation slots and an explicit RNG seed. Positions are data-driven; do not hard-code a speculative 2×3 board.
4. **Battle state:** own teams, slots, reserve/deck, card state, pending effects, phase, action counters and result. Define zone ownership and identity invariants deliberately rather than pretending they were recovered.
5. **Rules services:** enumerate legal moves; resolve actions, apply effects, and evaluate terminal state. Both player and AI submit the same validated command. Reject stale/dead/missing IDs and illegal targets before mutation.
6. **Presentation:** subscribe to ordered battle events; animate placeholders, bars, hit flashes and text separately. Fast-forward or reduced motion must not change outcomes. Use no unit/hero portraits during the current pass.
7. **Mode adapter:** validate mode-specific roster and starting conditions; produce a result summary for campaign/reward systems. Do not assume all modes share identical victory conditions.

### State machine proposed for the project

`SETUP → READY → AWAIT_COMMAND → RESOLVING → CHECK_RESULT → AWAIT_COMMAND or FINISHED`.

This is **our design**, not a reconstruction. Between phases, output typed events with stable card/slot IDs and explicit before/after values. At command acceptance capture the revision/turn token, validate against current state, and prevent double submission. Define a maximum trigger-work budget or deterministic cycle detection and report errors rather than hanging; the precise reference behavior is unknown. A resolving action should either finish as one consistent state transition or be rejected before changes; if complex operations can fail mid-resolution, implement and test a real rollback/snapshot mechanism rather than claiming atomicity.

### UI synchronization proposal

The simulation commits a result and returns an ordered event batch. The Godot view plays that batch sequentially (or skips it), then permits the next command. When a battle ends/leaves, cancel visual tweens and disconnect pending callbacks; don't apply gameplay a second time when a callback fires. This is a deliberate architecture decision and may differ from the reference's callback-driven implementation. Speed changes adjust playback only, not the number of damage events or RNG draws.

### Recommended development slices

1. Introduce stable battle-card IDs and a small battle-event schema alongside the current game; test snapshots, no portrait changes.
2. Separate move validation/resolution from the view while keeping today's current rules as an explicitly labeled compatibility ruleset.
3. Build configurable slots and reserve logic behind tests, then adapt the battle view and input together. Choose temporary formation/target rules explicitly until stronger reference evidence is available.
4. Add one data-driven ability and deterministic effect/trigger ordering; specify what happens on death, cancellation, chains and simultaneous damage.
5. Make AI consume legal commands; begin with a transparent baseline, not an invented claim about reference scoring.
6. Connect the campaign adapter and save/reward transaction only after battle result semantics are tested. Add modes independently after their own research.

No proposed file names are mandatory; fit implementation into the existing GDScript organization and Godot 4.7. C/C++ may be used for visual effects where useful, not as a replacement for GDScript game logic.

## 5. Acceptance tests before replacing battle

- **Identity/formation:** duplicate owned card definitions stay distinct; formation slots cannot contain the same battle instance twice; invalid slot/roster commands do not mutate state.
- **Commands:** reject wrong phase, stale turn token, wrong team, defeated attacker and invalid target. Repeat/rapid click cannot resolve an action twice.
- **Simulation:** the same starting snapshot, mode, seed and command sequence produces the same ordered events and result; different presentation speed does not consume combat RNG.
- **Damage/effects:** shield, damage, retaliation, death, effect duration and stacking follow documented project rules; test zero damage, overkill, simultaneous death and bounded trigger chains. Tests must not assert guessed values are reference facts.
- **UI lifecycle:** pause/skip/fast-forward and scene leave do not duplicate resolution; effects complete or cancel safely; missing visuals cannot block simulation. The UI remains understandable with reduced motion and placeholders.
- **Progression:** abandoning, losing and retrying cannot duplicate rewards or mutate owned card stats. Persist a completed result only through a tested, recoverable transaction path.
- **Compatibility:** run existing and new automated tests on Godot 4.7 and separately inspect desktop graphical behavior. Earlier 4.2 headless results are not 4.7 or visual validation.

## 6. Evidence still needed

- Exact serialized `IRectTransformArray` group membership and actual position transforms; multiple GLB position labels do not settle capacity/layout.
- Reliable call sequences for setup, readiness, target selection, turn transfer, result checking and dealing/redealing.
- Validated attack/retaliation, trigger and duration formulas, random-number use, death/revive and mode-specific victory conditions.
- Actual gameplay configuration tables and recorded behavior to distinguish rules from default-return stubs; configuration values may be remote or missing from this snapshot.
- Visual/audio study and PC UI adaptation; source interfaces alone cannot demonstrate animation appearance, sound, readability or feel.
