# Part 5: battle mechanics and Deck of Doom implementation plan

Reference: `black_deck_re` commit `16d344fad82b741779e8fe5505907d87e524aaca`. This is a research and design document, not a claim of complete reverse engineering. The C# exports contain many empty/default-return decompiler stubs and the native/ISIL dump has unsupported operations and invalid targets. `[C# declaration]` means a source field or method exists; `[asset observation]` is an inspected model hierarchy, not confirmed gameplay; `[ISIL observation]` is a narrowly described instruction sequence; `[Project]` means an original Deck of Doom rule or proposal.

Other reports: `CSHARP_BATTLE_FLOW_TO_GDSCRIPT.md`, `BATTLE_BOARD_AND_FEEDBACK_DEEP_DIVE.md`, and `ABILITY_EXECUTION_AND_DECK_OF_DOOM_PLAN.md`. Paths below refer to the reference root unless stated otherwise.

## 1. Architecture: field, controller, decision, delivery and display

`unity-scripts/BlackDeck/BlackDeck/IBattleLogics.cs` exposes distinct components for fields, AI, delivery, triggers, utilities and autoplay, as well as current teams, turn counters and action APIs. `IBattleLogicsFields.cs` exposes positions/cards/targets. `IBattleLogicsAI.cs` and `IBattleMoveResult.cs` expose candidate moves. `IBattleLogicsDelivery.cs` describes effect delivery. UI classes and animation APIs expose presentation.

This is an **architectural relationship**, not a verified call sequence. The declarations support separating responsibilities in our implementation, but do not prove when the original invokes each component, its rules, or whether it can run headless.

## 2. Formation and position data

### Exported model observations

The `models/BattleWindow.glb` node hierarchy was re-read directly:

- `[asset observation]` `EnemyCardsPosition` and `AllyCardsPosition` each have six named children: `Pos_0`, `Pos_1_Leader`, `Pos_2`, `Pos_3`, `Pos_4`, `Pos_5`. A separate node named `CardsPosition` has three other child names; its usage was not established.
- `[asset observation]` `models/GodsBattleWindow.glb` has six named positions per side, with `Pos_4_altar` instead of a leader-named position. These are different exported model variants.
- `[asset observation]` No explicit transform properties appeared on those individual position nodes in the exported GLB JSON. Their absent per-node transform data cannot establish original Unity UI coordinates or a 2×3 grid. Node names do **not** prove that all six positions hold active cards in every mode, that leaders are always deployed, or how many reserve cards there are.

### C# structure

`unity-scripts/BlackDeck.UI/BlackDeck/UI/BattleWindowFields.cs` declares ally/enemy lists of `RectTransformArray`, deck-count text, deck anchors and distinct default/overhead FX anchors. `unity-scripts/BlackDeck/BlackDeck/IBattleWindowFields.cs` exposes the position arrays. `unity-scripts/BlackDeck.Battle/BlackDeck/Battle/BattleLogicsFields.cs` declares nested position structures, `GenerateArray`, `TakeFreePosition`, `ClearPosition`, free-position count and mode-specific variants. `BattleCardArray.cs` holds a card, a `LeaderSlot` flag and UI transform reference; `BattleCardArray2D.cs` contains a list of card arrays. Stubbed bodies do not prove search priority, geometry, placement restrictions or persistence of the leader slot.

`[ISIL limitation]` The list-based `TakeFreePosition` section in `BattleLogicsFields.txt` contains unsupported instructions and an invalid jump target, so we cannot safely reconstruct placement order from it. Its getter/slot structures are valuable leads but not game rules.

**Next evidence:** inspect Unity serialized `RectTransformArray` links and original layout if available, correlate with real battles, and trace reliable placement code. Do not count generic child nodes as an authoritative playable formation.

## 3. Deck, field, cache and replacement

`[C# declaration]` `IBattleLogicsFields.cs` names cards in deck, on desk, in cache, remaining, started and killed, and exposes `AddCards`, `ClearPosition`, `ClearDeck`, free-position queries and resurrection/summoning. `BattleLogicsFields.cs` declares `GiveCards` overloads accepting an amount, as well as free-slot and mode-specific operations. `BattleLogics.cs` names initial dealing, redeal waiting and dealing routines.

These represent distinct **queries/operations**, but their sets may overlap or have different mode-specific semantics. The code checked does not prove deck draw order, starting card count, leader protection, whether replacing a defeated card is immediate, or that resurrection restores the same slot.

`[Project]` Our current `scripts/battle.gd` has one front unit per side and automatically replaces fallen units with the next; the hero appears after units. This is explicitly a project rule and differs from the richer reference position representation. Do not describe it as verified Black Deck behavior.

## 4. Turns and manual selection

`[C# declaration]` `IBattleLogics.cs` includes `StartBattle(bool randomTeamFirst = false)`, first/second team, several turn counters, an `OnTurnStarted` event, `MoveAvailable`, `StartMove(attacker,target)` and autoplay. `BattleLogics.cs` declares `NextTurn`, `TransferTurn`, `WaitForMoveStarted`, skip/continue queries, initial deal and game-end checks. These exported method bodies are stubs; an optional parameter's default doesn't prove every caller's first team.

`[C# declaration]` `BattleCardUI.cs` has tap/press handlers and `IFeatureBattleCard.cs` has card info, active/highlight state and tap/press operations. We have not reconstructed whether a tap selects an attacker, target, opens info, or does different things in different states. We cannot yet state whether each card acts once per round, the exact turn boundaries, or whether both teams use the same selection workflow.

`[ISIL limitation]` In `BattleLogics.txt`, inspected `CheckContinueTurn` contains seven `NotImplemented` markers; `CheckSkipTurn` contains 91 and three `Invalid` markers. These counts are properties of this dump, not a completeness score. The relevant async state-machine `MoveNext` paths also require investigation; method names cannot fill missing execution order.

## 5. Targets, attack patterns and AI

`[C# declaration]` Card config exposes an attack type, attack pattern and target count. `ConfigEnums.cs` names default, cross, vertical/horizontal line, random and all patterns. `IBattleLogicsFields.cs` exposes `GetCardsByAttackPattern` and ability-target queries. It also has `GetMaxPossibleAttackedCards`; its name alone does not give exact rules.

`[ISIL observation]` In `source-code/cpp2il_isil/IsilDump/BlackDeck.Battle/BlackDeck/Battle/BattleLogicsFields.txt`, the overload taking `(attackPattern, targetCard, targetsCount)` directly calls `FindCardsByAttackPattern` and returns its result. This establishes only a narrow delegation in that export; the called method's actual target selection, ordering and boundary handling are not reconstructed.

`[C# declaration]` `BattleLogicsAI.cs` declares lists of attack cards, targets and move results; `IBattleMoveResult.cs` contains attacker, target, result and balance-related fields. `IDataAI.cs` includes mode, level, perfect/error chance, ranged multiplier and aggressiveness; `AIConfig.cs` has mode-related player/bot fields. These indicate configurable AI concepts, **not** actual chance values, difficulty behavior or a complete algorithm.

`[ISIL observation/limitation]` `BattleLogicsAI.txt`'s `CalculateMoves` section contains named calls to `UpdateCards`, `UpdateVariation` and `ChoiceMove`, but also unsupported conditional instructions. The large `ChoiceMove` section contains 203 `NotImplemented` and 11 `Invalid` markers. We do not infer the precise path, score, probabilities, tie-breaking or quality of decisions from those method names.

**Project application:** implement one authoritative legal-action function and let both player input and an independently designed AI submit the same command. Prefer a deterministic, explainable initial strategy and safe seeded tie-breaking over pretending to reproduce the reference AI.

## 6. Death, victory, mode differences and UI timing

`[C# declaration]` The controller has `CheckGameIsEnd`, `CheckGameIsWin`, `CheckGameIsLose`, `IsLeadersAlive`, `CheckLeaderIsAlive` and mode-specific guild boss/gods routines. The fields expose guild-boss damage and altar HP. This establishes different data/entry points, not a universal “kill leader to win” rule or exact boss/altar victory conditions.

`[ISIL limitation]` In `BattleLogics.txt`, selected `CheckGameIsEnd`, `CheckGameIsWin` and `CheckGameIsLose` sections contain respectively 126/49/11 `NotImplemented` markers; the first two also have invalid targets. The complete logic cannot be inferred reliably. Other modes might use different paths.

`[C# declaration]` Battle animations expose hit/full-completion callbacks and separate melee, ranged and projectile routines. Autoplay exposes speed controls and `IFeatureAutoBattle` has `isUi` overloads; this does not prove animation speed or presence is irrelevant to reference simulation. That property will be an **intentional requirement** for our game.

## 7. Current Deck of Doom behavior and test protection

Reference to our own `scripts/battle.gd`, `scripts/game_state.gd`, `scripts/desktop.gd` and `tests/battle_smoke.gd`:

- The default deck has eight selected unit-definition IDs. The battle starts with eight units per side and a hero on each side; only the current front fights, and a fallen front is replaced immediately.
- A single `player_attack()` executes the player's action and then, if battle is ongoing, the enemy action. It has no independent user choice of arbitrary attacker/target or general formation map.
- Melee retaliation, ranged behavior, elemental status ticks, winner checks and the simultaneous-hero-death loss are hard-coded local choices; smoke tests assert some of these choices. They are not confirmed reference rules.
- The UI uses `desktop.gd`, which currently has portrait preloads and a left rail. Those conflict with the user's current placeholder/no-portrait and bottom-navigation direction. A battle-engine refactor must not claim visual compliance without addressing and graphically testing the actual interface.
- Current tests are valuable compatibility checks, but no Godot 4.7 or graphical test was run in this research pass. The `project.godot` feature marker currently says 4.2, so even successful old 4.2 headless runs cannot establish target-engine compatibility.

## 8. Original GDScript architecture proposal

This entire section is `[Project]`, not Black Deck evidence. It is a practical design candidate; numeric rules, layout and balance must be decided deliberately and tested.

### 8.1 Battle setup and identifiers

- Validate a `BattleSetup` containing a mode-rules ID/version, roster snapshots, initial topology and RNG seed. A roster card uses a distinct battle-instance ID; persistent owned IDs are references, not mutable battle data.
- Configure slots as data: stable slot IDs, team, role/tags (e.g., a project-defined leader slot if desired) and explicit adjacency/ordering. Don't hard-code a speculative reference `2×3` formation. The renderer maps slots to desktop coordinates; simulation never reads screen coordinates.
- Define zone ownership for our engine: reserve, board, defeated, removed and transient summon. A battle instance occupies at most one exclusive zone/slot; if we need historical queries, use separate immutable records rather than multiple ownership lists.
- Validate no duplicate battle IDs, unknown slot references, invalid roster or incompatible mode. Avoid modifying persistent collection during setup.

### 8.2 Phases and legal commands

A proposed phase machine is `SETUP → READY → AWAIT_ACTION → RESOLVING → CHECK_END → AWAIT_ACTION / FINISHED`. Use an incrementing state revision or turn token. An action contains an action ID, team, actor ID, target ID(s), action type and expected revision. The rules layer returns either accepted events or a reason for rejection.

**Suggested, explicitly provisional initial rules:** a mode config chooses first team; legal actors are living/ready units on the current team; target rules are defined by the equipped attack profile and topology; the next-action policy is mode data. These are not established reference mechanics. Final values/behavior need project decisions and balancing.

Human selection and AI use the same legal-action list. When cards move/die between selection and confirmation, revalidate at commit and display an understandable stale-target message. A single click/press should not directly deal damage in a UI callback.

### 8.3 Project-defined targeting patterns

Implement patterns as data-driven topology queries, not visual names alone. A single target returns the chosen legal target; a cross or line pattern should use explicitly declared adjacency/row/column relationships; an all pattern applies to a defined eligible set; a random pattern uses injected battle RNG and a stable pre-sort order. Each definition must specify inclusion/exclusion, number of targets, boundaries, behavior at empty slots and whether the primary target is always included. Those are our design choices and require examples/tests before shipping.

Target filtering, effect-owner/source, attack eligibility and taunt/stealth-like priorities should be separate policies. Never infer that a portrait with a bow is mechanically ranged or that a tank always forces targeting.

### 8.4 Resolution and terminal results

Resolve a validated action once against a staged state. Record deterministic ordered events for attack declaration, optional effect triggers, damage/shield changes, deaths, replacement and result. The exact event ordering, retaliation policy, simultaneous death outcome, turn advancement and whether reserves protect a leader are **open project decisions**, not reference facts. Reject unsupported abilities rather than silently applying misleading generic damage.

Use a bounded trigger/event work queue, stable order and rollback/staging if a resolution can fail after mutation. Define a mode-specific result policy, e.g. a campaign defeat when a chosen objective fails, a damage-score outcome for a future boss mode, or an altar objective if designed. These examples are not recovered reference rules. A terminal result must be committed once; leaving/canceling presentation cannot cause a duplicate reward.

### 8.5 Presentation, input and animation

Render the battle on the selected PC-first concept with **empty card frames**, no unit/hero portraits during the current pass. Display active team, valid actors/targets, current/max values, status descriptions and deck/reserve counts where applicable. Bottom navigation applies to the main navigation UI; battle controls should be placed intentionally without reviving the rejected left-rail layout.

A presentation controller plays the already-resolved ordered event stream using original motion, impact, glows, projectiles, number popups, audio and non-color status cues. Pause/fast/reduced-motion/skip only alter playback. Cancel tweens and pending visual callbacks on leaving; callbacks must not apply damage a second time. Desktop keyboard/mouse, 1920×1080 readability, color contrast and later phone adaptation need separate graphical tests.

### 8.6 AI and replay

A transparent baseline AI can rank legal commands using an explicit heuristic chosen by our designers, with deterministic tie-breaking or a battle-only seeded RNG. It must never choose an illegal move or mutate state during evaluation. Keep tuning mode-specific but don't copy unverified `PerfectChance`/`ErrorChance` semantics. A replay consists of initial snapshot, mode/rule version, seed and accepted commands (or committed ordered events); identical inputs should produce identical simulation outputs. Network authority/anti-cheat is a separate future design.

## 9. Staged migration without breaking play

1. Capture existing battle behavior in compatibility tests, including effects and simultaneous-death policy. Keep current game playable while building new components.
2. Introduce battle-instance IDs, immutable input snapshots and a structured event log around the **current** front-card rules. No new enemy strength/turn rules yet; adapt UI without violating the current placeholder constraint.
3. Extract pure legal-action and resolution services; preserve today's sequence as a compatibility ruleset, independent from animation callbacks. Test duplicate commands and failure/cancellation.
4. Add configurable slot topology, reserve management, selection/highlighting and one new mode behind a clear rule version. Update UI and tests together; provisional layout/rules are ours, not asserted reference facts.
5. Add one tested data-driven ability and deterministic AI, then mode-specific outcomes. Connect campaign results and rewards through a recoverable transaction; do not duplicate grants on retry.
6. Validate on Godot 4.7 with actual graphical desktop review. The earlier 4.2 headless tests do not establish this.

## 10. Acceptance and edge-case matrix

- **Setup and topology:** reject duplicate IDs, invalid slots, invalid positions, bad team/mode, oversized roster and impossible adjacency; no persistent data changes on failure. Test empty reserve and leaders only if the chosen mode permits them.
- **Targeting:** chosen enemy, non-targetable/defeated/friendly target, range/pattern, edge/corner/empty positions, missing primary, changed state and simultaneous multi-target damage. Check order and seeded randomness.
- **Turns:** first-team policy, readiness, skipped/frozen actors, no legal move, effect tick, multiple actors and turn-boundary counters. Replaying a stale command must not take another action.
- **Damage/death:** zero, shield, overkill, retaliation, dying from a start-of-turn effect, simultaneous defeat, summoned unit death, replacement and resurrection. Expected values must follow the chosen project rule, not unsupported reference guesses.
- **Mode endings:** win, loss, draw/timeout if supported, leave/abandon, boss-score and altar-mode policies separately. Exact simultaneous defeat resolution must be documented.
- **Safety:** repeated clicks, AI retries, trigger cycles/work budget, invalid commands and exception/write failure must not leave partial state or duplicate rewards. Do not claim atomicity until staging/rollback and persistence are implemented and tested.
- **Reproducibility:** same mode, snapshot, seed and accepted command order produce identical final state/events; speed/skip/paused visual playback cannot change RNG or outcome.
- **Graphical:** click and keyboard focus, target readability, empty portrait frames, original FX layering, reduced motion/flashes, window scaling and PC 1920×1080 visual QA. Separate phone adaptation follows later.

## 11. Next investigation

1. Recover position-array serialization and compare a real battle recording, including active card count, placement, input and reserve behavior.
2. Trace async `NextTurn`/dealing state machines and win/lose branches using a reliable representation; log unresolved calls and instruction gaps.
3. Establish whether HP/Strength/attack are the same or distinct through configurations and reproducible damage examples.
4. Inspect actual mode start/end handlers before defining campaign, tower, arena and guild outcomes.
5. Build Deck of Doom's original GDScript model and deterministic tests in vertical slices when implementation begins; research alone does not create a playable multi-position battle.
