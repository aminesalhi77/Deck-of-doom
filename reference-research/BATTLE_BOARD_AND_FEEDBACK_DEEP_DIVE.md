# Deep dive: board, target selection and combat feedback

## Question and scope

How much of the reference's board and combat presentation can be established by cross-checking model exports, UI declarations, combat declarations and selected low-level output? What must Deck of Doom decide itself before replacing its current one-card-per-side battle?

Pinned reference commit: `16d344fad82b741779e8fe5505907d87e524aaca`. Source paths below are relative to its root. The game was not run. User-supplied `reference/` images are generated concepts, not verified runtime screenshots. C# decompiler placeholders are not behavior. This is a deep investigation of a small area, not a claim that the rest of the archive has been reviewed.

## 1. Cross-source evidence: what is actually known

### 1.1 Position groups and presentation

**Model evidence.** In `models/BattleWindow.glb`, the `EnemyCardsPosition` node has exactly six direct children named `Pos_0`, `Pos_1_Leader`, `Pos_2`, `Pos_3`, `Pos_4`, `Pos_5`. `AllyCardsPosition` has the same six names. In `models/GodsBattleWindow.glb`, the corresponding groups also have six direct children, but use `Pos_4_altar` instead of `Pos_1_Leader`. These are properties of the **exported hierarchy** for these two assets. There is no proof here that every child is occupied, active, legal, visible, or used for normal battles.

**Critical limitation:** in these two GLB JSON exports the position-group and position-child objects have names and child links but no explicit `translation`, `rotation`, `scale` or `matrix` entries. The GLTF default transform therefore applies *in the export*. This does not recover Unity `RectTransform` anchors, offsets, dimensions or runtime layout. It is not valid evidence that all cards were visually stacked at the same point in the original game, nor can these files alone establish a 2×3 grid or any coordinate values. Other Unity assets, source fields, prefabs, or observations could supply missing information, but have not yet been established as such.

**UI declaration evidence.** `unity-scripts/BlackDeck.UI/BlackDeck/UI/BattleWindowFields.cs` declares `List<RectTransformArray>` for each side. `RectTransformArray.cs` wraps a list of `RectTransform` references; `unity-scripts/BlackDeck/BlackDeck/IRectTransformArray.cs` exposes that list. UI fields also expose deck positions, card position canvas groups and separate default/overhead effect and arrow transforms. These are authored references, not evidence of their actual serialized contents or ordering.

**Combat declaration evidence.** `unity-scripts/BlackDeck.Battle/BlackDeck/Battle/BattleLogicsFields.cs` has team-specific `List<BattleCardArray2D>` containers and a `GenerateArray(IReadOnlyList<IRectTransformArray>)` signature. `BattleCardArray2D.cs` holds a list of `BattleCardArray`, and `BattleCardArray.cs` declares a card, `LeaderSlot` and a `RectTransform`. `BattleCard.cs` declares an internally settable `SlotID` and `CreateController(RectTransform, bool)`.

**What this supports:** a relationship is intended between UI position references, board containers and individual card controllers. It also shows why a pure Godot rules model should not directly depend on a UI node: even if a reference implementation couples them, keeping slot state separate makes headless testing and layout adaptation easier.

**What this does not establish:** array length at runtime, how the two dimensions map to rows/columns, slot-index arithmetic, whether position 1 is always the actual leader, replacement priorities, neighbor relationships, legal moves or a six-card-per-side limit. The original code's `GenerateArray` method body is a stub. The lifted ISIL block contains many unsupported instructions.

### 1.2 Placement and board zones

`BattleLogicsFields.cs` declares distinct ally/enemy deck, on-desk and cache collections; `GetKilledCards`, `GetRemainingCard`, `GiveLeaderCard`, asynchronous `GiveCards`, `TakeFreePosition`, `ClearPosition`, `GetFreePositionCount`, `Summoning`, and `ChangeControl` are also present. The normal-mode placement helper takes a `toLeaderSlot` flag; separate `GodsTakeFreePosition` and guild-boss methods are declared.

**Supported conclusion:** there are distinct named concepts for reserve, on-board placement, cache, defeated cards and mode-specific paths. Some functions accept a leader-slot parameter. These declarations do not prove when replacement occurs, the preferred slot, whether all zones are exclusive, or leader protection.

**Important distinction:** `GetKilledCards` as a method and `_cardsOnCache` as a collection are not evidence of a single generic discard pile. A design that treats a defeated card as equivalent to a temporarily cached, transformed, exiled or summoned card could produce incorrect behavior. Exact reference semantics remain unknown; choose and test our own explicit zone transitions.

### 1.3 Attack patterns and target filters

Evidence sources: `BattleLogicsFields.cs`, `unity-scripts/BlackDeck/BlackDeck/IBattleLogicsFields.cs`, `unity-scripts/BlackDeck.Core/BlackDeck/ConfigEnums.cs`, and `unity-scripts/BlackDeck.Config/BlackDeck/Config/AbilityBaseObject.cs`.

- The attack-pattern enum names `Default`, `Cross`, `LineVertical`, `LineHorizontal`, `Random` and `All`. The `Count` sentinel is **not** part of this enum.
- The combat interface exposes both `GetCardsByAttackPattern(attacker, target)` and `GetCardsByAttackPattern(pattern, target, targetsCount)`; it separately exposes maximum attacked cards and ability-oriented `GetTargets(ability, targets, isTrigger)`.
- The implementation declares `GetCardNeighbors`, `GetMirrorCards`, `GetPositionOnDesk`, `CheckTargetType`, `CheckTargetFilterType`, `CheckTargetTags`, `CheckTargetPriorityMode`, `ValidateCards`, and a group-selection helper. It also declares different default and guild-boss neighbor mappings.
- The ability config declares target count, target type, filter, priority and target tags. The presence of separate helper names **does not establish their call order**. Do not build a pipeline based solely on declaration order.

**Limited cross-check:** in `source-code/cpp2il_isil/IsilDump/BlackDeck.Battle/BlackDeck/Battle/BattleLogicsFields.txt`, the overload with explicit pattern, target and count consists of a named call to `FindCardsByAttackPattern` followed by return. This supports that direct delegation in this export. The target method's lifted block is roughly 1,000 instruction lines with 65 `NotImplemented` markers; its algorithm and exact pattern shapes remain unresolved. The neighboring, coordinate and placement routines also contain unsupported instructions. No probability, targeting priority, adjacency or row/column geometry is recovered.

**Do not infer:** that `Cross` includes the center, that `LineHorizontal` means a particular on-screen orientation, that random selection is uniform or without replacement, or that a visually highlighted card is always a valid attack target. Those are open questions for both research and our implementation.

### 1.4 Interaction versus effects

`IBattleLogicsDelivery.cs` declares asynchronous `StartMove(attacker, target)` and effect-delivery methods. `IBattleWindowAnimation.cs` declares `BaseAttack` and `RangedAttack` with both `onCompleteHit` and `onCompleteFull` callbacks, as well as projectile and shake methods. `BattleWindowLogic.cs` declares card-arrival, fade, order, turn-text and deck-count methods. `BattleWindowFX.cs` declares normal/overhead effect handling and per-card damage bubbles.

This establishes that the reference exports distinguish **names** for logical actions, animations, hit callbacks and complete callbacks. It does **not** prove whether damage was applied before, at, or after a hit callback, whether actions await visuals, what happens on cancellation, or if audio is synchronized. Low-level `BaseAttack`, `RangedAttack` and `GiveCard` exports contain many unsupported instructions.

**Our engineering recommendation, not reference fact:** calculate and commit deterministic combat outcomes independently of cosmetic animation playback. Render a sequenced event record with a deliberate impact point; if animation is canceled, skipped or reduced, reconcile the UI to the committed state instead of dropping or repeating damage. If choosing a gameplay pause model, define it explicitly rather than letting tweens accidentally pause state.

## 2. Current Deck of Doom code — traced behavior

These are observations of the current checkout, not claims about the reference game. They have not been re-tested in Godot 4.7 during this research pass.

1. `project.godot` starts `scenes/desktop.tscn`, uses a 1920×1080 design viewport, GL compatibility and currently declares feature string `4.2`; this is **not** verification of Godot 4.7 compatibility.
2. `scripts/battle.gd` stores player/enemy unit arrays and one index per side. `player_front()` / `enemy_front()` return only one current unit, falling back to the hero. There is no selectable multi-position board or real multi-target pattern evaluator.
3. `player_attack()` executes a player turn and, if combat remains active, an enemy turn. `_take_turn()` ticks effects, resolves deaths, skips a defeated actor's action, applies a named passive, skips frozen actors and strikes the opposing front card. These details describe our current code only.
4. `_strike()` snapshots the attacker's current Strength and, for melee, the defender's current Strength as retaliation; both are reduced before `_resolve_deaths()` runs. It then applies an attack element if the defender survives, even if the attacker died to retaliation. The smoke tests deliberately expect simultaneous retaliation and test same-element immunity, refresh, and several durations. None is thereby proved to be Black Deck behavior.
5. `_resolve_deaths()` advances each defeated front index once and then checks the two hero Strength values. If both heroes are dead, player defeat takes precedence. Tests explicitly encode that outcome. Handling of already-dead consecutive reserve entries is not covered by the shown test; it should be specified before relying on that edge case.
6. `scripts/desktop.gd` paints one allied and one enemy card, an Attack button and a history button. `Space` invokes the Attack button's coordinates. The card is not a target-selection control in `_is_interactive` or `_desktop_battle_click`. An `attack_flash` is a centered decorative circle, not a source-to-target attack animation.
7. `_draw_desktop_card()` calls `_draw_portrait()` and has animated glows unless reduced motion is active. `RAIL_ITEMS` and `_draw_rail()` implement primary navigation on the left; `_draw_desktop_footer()` currently draws text, not bottom navigation. These conflict with the user's current no-portrait and bottom-navigation requirements.
8. Existing `tests/battle_smoke.gd` exercises current simplified behavior. It is valuable as a record of *existing project behavior*, not a conformance suite for the unrecovered reference. Earlier 4.2 headless results do not establish 4.7 or visual correctness.

## 3. Design decisions required before a real positional implementation

These are **open design choices**, not recovered reference rules and not yet implemented project commitments.

| Decision | Why it matters | Evidence needed / proposed way to decide |
| --- | --- | --- |
| Slot topology | A graph, 2D grid and ordered list yield different neighbors/patterns. | Recover serialized UI/config or independently observe real battles; otherwise choose an original topology and document it. |
| Starter deployment and leader position | Determines initial tactical options and target protection. | Verify lifecycle/call sites or decide a mode-specific setup; don't derive occupancy from six UI nodes. |
| Target legality | Direct-click targeting, forced targeting and AI-only selection have different UI. | Trace move availability and input controllers; specify per-attacker valid-target query and invalid-action feedback. |
| Pattern expansion | A center-inclusive cross versus an exclusive cross affects damage. | Establish coordinate convention, edge clipping, empty slots, duplicates and actor/team exclusions with examples. |
| Random selection | Hover previews must not consume RNG or change the eventual result. | Decide sampling/replacement/tie policy; store seed/state and make previews describe possible targets without rolling. |
| Simultaneous deaths | Replacement and death triggers may race. | Decide atomic batch boundaries, ties and winner/draw policy; current PvE code resolves ties as defeat. |
| Replacements and summons | Multiple empty cells and full boards require defined ordering/failure behavior. | Define FIFO/priority, spawn identity, cap and valid entry positions; test full board and simultaneous vacancies. |
| Trigger/event ordering | Chains and visual playback can duplicate or omit consequences. | Specify phase order, event IDs, recursion limit, snapshots and cancellation semantics before gameplay changes. |
| AI and autoplay | A logic action must not depend on pointer position or visual completion. | Consume the same legal-action API; test deterministic seeds, pause, speed, stale targets and terminal state. |
| UI adaptation | Shared gameplay coordinates can map to different PC/phone views. | Use stable slot identifiers and separate view adapters; test both layouts without hard-coding screen pixel positions in battle rules. |

## 4. Proposed acceptance-test matrix for a future positional system

These are **tests to write after the rules are chosen**. Where there are multiple possible outcomes, the test must encode the chosen policy; no outcome below is claimed to be the reference behavior.

### Model and targeting

- Each active battle-card instance has a stable unique ID. A board slot has at most one occupant; a card cannot be simultaneously in two active positions. Team/zone/slot changes are explicit and verifiable.
- Set up boards with no units, one unit, all slots filled, corners/edges and disconnected/holey positions. Ask the legal-target function and each pattern function for results; compare with manually documented topology examples.
- Pattern expansion handles empty cells, target death/removal between preview and commit, invalid/mismatched team, duplicate occupants and inaccessible targets according to a written policy. Result lists must not contain accidental duplicates unless the chosen rule explicitly permits repeated hits.
- Compare a preview with the eventual committed action without consuming or rerolling random state during hover. Invalid commands should not advance turn state, consume RNG or create damage events unless explicitly designed to do so.
- Inspect self-targets, allies, enemies, neighbors and mirrored positions separately; a rectangular visual layout does not guarantee neighbor rules are geometric.

### Ordering and terminal states

- Cover attacker death by pre-turn damage, defender death, mutual lethal damage, hero death, summon on death, multiple simultaneous vacancies, death-trigger cascades, zero reserves and both teams reaching terminal state together. Write expected event sequences explicitly for the chosen policy.
- Verify that repeated presentation callbacks, canceled playback, screen changes or skipped effects cannot apply damage, rewards or death transitions twice. Resolve state once, then allow replay/skip of presentation independently.
- Run the same command sequence and seed with normal, fast, no-animation and reduced-motion presentation; final combat state and event IDs should agree. Define pause semantics and verify no accidental double-action on resume.

### UI and accessibility

- Test keyboard, pointer and eventually touch selection against the same legality result. Show selected attacker, primary target, affected positions and a non-color-only invalid/disabled reason.
- During attacks, ensure status counters, Strength and target identity remain readable; effects do not cover navigation, selected targets or health information. Transient effects expire after cancellation, modal changes and replay.
- Confirm bottom navigation, no displayed hero/unit portraits during the current pass, correct 1920×1080 scaling, readable history and reduced-motion behavior with actual Godot 4.7 graphical testing. No such validation occurred in this research pass.

## 5. Highest-value next evidence

1. Locate original serialized Unity UI/prefab data or another trustworthy runtime representation of the actual `RectTransformArray` contents and positions. Keep scene node names separate from geometric facts.
2. Trace move-selection and target-input call sites across `BlackDeck.UI`, `BlackDeck.Feature` and `BlackDeck.Battle`; distinguish manual selection from AI selection and display-only highlights.
3. Trace `FindCardsByAttackPattern`, neighbors, setup, fill and death handling using better-supported disassembly or independently observed battles. Record exact paths, unresolved instructions and confidence for each claim.
4. Before modifying gameplay, agree on the desired initial formation and precise rules or mark them explicitly as original Deck of Doom decisions. Implement and test state and actions first, then build the PC view and later phone view.

## 6. Follow-up: input and card-controller trace

- `unity-scripts/BlackDeck.UI/BlackDeck/UI/BattleCardUI.cs` requires `BattleCardUIButton` and declares virtual `OnTap` and `OnPress` methods, plus an `IFeatureBattle` reference. `BattleCardUIButton.cs` derives from `DefaultButton`. The C# bodies/getters are placeholders, so these declarations do not establish their actual interaction or sound.
- `unity-scripts/BlackDeck.Feature/BlackDeck/Features/FeatureBattleCard.cs` declares bidirectional card/UI dictionaries, a last-tapped-card field, `OnTapCard`, `OnPressCard`, `ShowCardInfo`, `CheckAvailableMove`, `ActiveTeamCards` and highlight/active-state methods. `unity-scripts/BlackDeck/BlackDeck/IFeatureBattleCard.cs` exposes related tap/press/card-view operations. This is stronger evidence that a card-interaction subsystem exists, but **not** evidence that a single tap attacks, that every card is directly selectable, or that a specific highlight means legal target.
- Selected ISIL from `.../BlackDeck.Feature/.../FeatureBattleCard.txt` contains named `GetCard` calls within both `OnTapCard` and `OnPressCard`. It also contains named move-condition, effect and active-team helper calls in `CheckAvailableMove`. The former two have 68 and 59 unsupported-instruction markers respectively; `CheckAvailableMove` has 182. Conditions and execution order remain unresolved. Corresponding `BattleCardUI.OnTap`/`OnPress` exports contain unresolved indirect calls and seven unsupported markers each. No complete UI-to-attack call chain is established.
- Follow-up: inspect named call sites, inherited button handlers and any usable serialized event wiring. Test alternate hypotheses: tap could show info, select a card, invoke a move, or vary by state/mode. Do not decide among them from names alone.
