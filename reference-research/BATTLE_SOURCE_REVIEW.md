# Reference study — battle source, file-by-file

## Scope and how to interpret this document

This is pass 2 of a continuing study. See `RESEARCH_LOG.md` for source commit, evidence definitions, existing Deck of Doom rules and overall progress. The source examined is the `unity-scripts/BlackDeck.Battle/` C# export at commit `16d344fad82b741779e8fe5505907d87e524aaca`, plus 29 related `unity-scripts/BlackDeck/BlackDeck/IBattle*.cs` interface files and selected `cpp2il_isil` output.

All **22 C# files in the battle module** were reviewed at the level of their top-level fields, methods and exported bodies. Twenty contain battle/data declarations; two are generated assembly metadata. This is **not** a full recovery of the original algorithm: the body scan found that the identifiable top-level method bodies are empty, return defaults, or assign default out-parameters. Nested methods, compiler state machines and every corresponding disassembly block have not been semantically reconstructed. `return false`, `return null`, enum defaults and similar placeholders in this export must not be interpreted as actual game behavior.

The 29 related interfaces expose signatures and properties, not method implementation. Type and method names below support inferences about intended structure; they do **not** prove an executable rule or a specific player's experience.

## 1. Individual battle module files

Paths below are relative to `unity-scripts/BlackDeck.Battle/`. For every row, **unknown** includes actual implementation, timing, ordering, numeric parameters and mode-specific differences unless independently documented.

| File | Observed declarations | Important unknowns / Deck of Doom implication |
| --- | --- | --- |
| `BlackDeck/Battle/BattleCard.cs` | Battle identity, deck/config references, slot ID, card state, tag matching and transformation-related methods. | Identity lifetime, slot assignment and transformation inheritance are unverified. Keep card-instance IDs distinct from immutable card definitions. |
| `BlackDeck/Battle/BattleCardAbilityBase.cs` | Ability owner/source/configuration, tags, trigger categories, per-side turn/trigger limits, chance checks, effect generation and usage methods. | No reliable probability formula, counter reset timing or target-use order. Model caps and RNG explicitly rather than assuming the reference behavior. |
| `BlackDeck/Battle/BattleCardAbilityNone.cs` | Minimal specialized ability type with constructor. | No functional rule was recoverable; do not infer behavior from its name alone. |
| `BlackDeck/Battle/BattleCardAbilityResurrection.cs` | A specialized ability type exposes effect generation for a target. | Who can be revived, location, retained effects, timing and limits are unknown. |
| `BlackDeck/Battle/BattleCardAbilityTransformation.cs` | A specialized effect generator declares availability checks involving target cards, configs and tags. | Replacement stats, abilities, identity, duration and reversal are unknown. |
| `BlackDeck/Battle/BattleCardArray.cs` | A card holder references a card, a leader-slot flag and a UI position, with set/clear declarations. | It mixes logical placement with a UI transform; do not duplicate that coupling in our model. Number and meaning of slots remain unverified. |
| `BlackDeck/Battle/BattleCardArray2D.cs` | Container of card-holder arrays, with default and count-based constructors. | Exact dimensions and neighbor mapping cannot be inferred from the class alone. |
| `BlackDeck/Battle/BattleCardDamageInfo.cs` | A damage value and flags named evasion, block, parry, critical and armor. | Rules, order and whether flags can coexist are unknown. Treat outcomes as structured data before designing any probabilities. |
| `BlackDeck/Battle/BattleCardEffect.cs` | Effect identity, owner/source/target, origin references, trigger context, value, value cap, duration, pause, suppression, removal-on-death and update methods. | Timing, cap calculation, persistence and source attribution behavior are unrecovered. Define ours and test it independently. |
| `BlackDeck/Battle/BattleCardState.cs` | Initial/max/current Strength; modifiers; ability/effect/status lists; flags for death, shielding, stealth, summoning, transformation, resurrection and other states; methods for applying effects and updating state. | The many default getters and methods are stubs. No valid exact damage/evasion/critical/retaliation/death formulas can be recovered from this C# file. |
| `BlackDeck/Battle/BattleLogics.cs` | Central battle lifecycle, state/counters, explicit first/second teams, async start/move/turn/death/replacement methods and mode-specific hooks. Declares constants named base/start/give-card/death delays. | Declared delay numbers do not establish when or whether each is used. Action ordering, timing, win conditions and special-mode differences remain unknown. |
| `BlackDeck/Battle/BattleLogicsAI.cs` | Lists of possible attackers/targets, candidate move results, separate bot/player AI configs, move-selection and balance-evaluation declarations. | Scoring, randomization, legality checks, tie breaks and difficulty behavior are unknown. |
| `BlackDeck/Battle/BattleLogicsAds.cs` | Declarations for ad-related revival, visibility, placement and card-power query. | Monetization and revival conditions are unverified; do not introduce ads or real-money behavior into Deck of Doom on this evidence. |
| `BlackDeck/Battle/BattleLogicsAutoplay.cs` | Auto-play enable state, cancellation/stop/reset, speed change and settings interfaces; a private maximum-speed constant exists. | Actual displayed speed choices, unlocks, real timing and pause semantics are unknown. Any auto mode we build needs its own safety rules. |
| `BlackDeck/Battle/BattleLogicsDelivery.cs` | Effect batches, processing order containers, start/finish callbacks, attack delivery, effect combination, trample-related and visual-effect-type lookups. | The actual resolution order and whether animations gate damage cannot be recovered. Use explicit event phases and avoid tying simulation correctness to rendering. |
| `BlackDeck/Battle/BattleLogicsFields.cs` | Team-specific board/deck/cache collections; positions, free-slot query, targeting, filtering, priority, neighbor and mirror queries; placement, clearing, summoning, control changes; alternate-mode hooks. | Signatures show capability, not deployment/targeting rules. Do not infer exact slot mapping or free-slot priority. |
| `BlackDeck/Battle/BattleLogicsTrigger.cs` | Dispatch declarations for battle start, spawn, damage, parry, shield break, transformation, phase-in, death, distribution, reincarnation and chain damage. | Trigger sequencing, duplicate suppression, recursion/loop handling and target snapshots remain unknown. |
| `BlackDeck/Battle/BattleLogicsUtils.cs` | Tags for summoned/transformed/healthy/damaged and special states; declared helpers for retaliation, combining/delivering effects, patterns and tag checks. A private critical-damage constant is declared. | Do not apply its constant or tag names as game rules: methods are stubs and context/usage are unknown. |
| `BlackDeck/Battle/BattleMoveResult.cs` | Attacker, target, balance-related values and a target-aggressiveness field. | There is no recovered evaluation function or proof of actual selection criteria. |
| `BlackDeck/Data/BattleLogs.cs` | Per-side card statistics, applied-effect list, attack/death/revive callbacks, deck summaries and aggregate history exports. | Exact retained data, privacy implications, serialization format and reward use are unknown. Our player-facing history should be independently designed. |
| `Properties/AssemblyInfo.cs` | Generated assembly identity metadata. | No gameplay rule. |
| `UnitySourceGeneratedAssemblyMonoScriptTypes_v1.cs` | Unity-generated registration metadata. | No trustworthy combat rule. |

## 2. Companion interfaces — individual review ledger

All paths are relative to `unity-scripts/BlackDeck/BlackDeck/`. The summaries describe declarations, not proof of runtime behavior.

### Combat state and records

- `IBattleCard.cs`: card identity, team-independent slot ID, config/state references and tag/transformation interfaces.
- `IBattleCardState.cs`: initial/max/current Strength, readiness/death/state flags, abilities, effects, damage tracking, status application, death and regeneration-related interfaces.
- `IBattleCardAbilityBase.cs`: owner/source, configuration, trigger categories, effect generation, limits, counters and chance-related methods.
- `IBattleCardEffect.cs`: effect metadata and owner/source/target/trigger references; value, duration and updates.
- `IBattleDataCardEffect.cs`: serialized source/target identity, target-side flag and tags.
- `IBattleCardDamageInfo.cs`: damage amount plus outcome flags.
- `IBattleMoveResult.cs`: attacking card, target and balance/result values.
- `IBattleStats.cs`: entry turn, attacks, times attacked, death marker and turn.
- `IBattleDataDeadResult.cs`: card-config ID, last-attacker tags and death turn.
- `IBattleLogs.cs`: attack, effect, death and revival callbacks plus battle/deck summaries.

### Combat orchestration

- `IBattleLogics.cs`: lifecycle, team turns, state flags, async movement/waits, cards and subsystem references.
- `IBattleLogicsAI.cs`: possible moves, chosen move and evaluation entry point.
- `IBattleLogicsFields.cs`: board, deck, placement, target selection, effects and special-mode data.
- `IBattleLogicsDelivery.cs`: effect batches, delivery and starting moves.
- `IBattleLogicsTrigger.cs`: trigger dispatch for battle, card and effect events.
- `IBattleLogicsUtils.cs`: shared retaliation/pattern/tag-related queries and named tag accessors.
- `IBattleLogicsAutoplay.cs`: enable, cancellation, reset and speed-control operations.

### Battle presentation interfaces

- `IBattleCardUI.cs`: card UI position, scale, order, logic/FX and setup/release.
- `IBattleCardUILogic.cs`: attack/pattern icons, Strength display, visibility, highlight, active state, shields and counters.
- `IBattleCardUIFX.cs`: status visuals, duration/value, deflection and animated dagger hooks.
- `IBattleCardEffectUIData.cs`: status icon, quality, duration and optional source/equipment metadata.
- `IBattleCardUIAbilityIconData.cs`: ability icon name and boost category.
- `IBattleWindow.cs`: fields, assets, animation, effects, logic and utilities grouped under a screen.
- `IBattleWindowAnimation.cs`: melee/ranged attack, effect arrows, shake, move and hit/completion callbacks.
- `IBattleWindowAsset.cs`: elemental/ground/shield texture references; this says nothing about use rights.
- `IBattleWindowFX.cs`: damage bubbles, particle/canvas/animation effects and callbacks.
- `IBattleWindowFields.cs`: board/deck positions, status bar, controls and special-mode presentation references.
- `IBattleWindowLogic.cs`: displayed turn/deck counts, card arrival, board fades, background and auto/speed control visibility.
- `IBattleWindowUtils.cs`: debug overlay controls rather than player rules.

## 3. Limited cross-check of disassembly exports

Selected `cpp2il_isil/IsilDump/BlackDeck.Battle/BlackDeck/Battle/` entries for retaliation, targeting, free-position counting, AI move calculation and displayed speed were located and sampled. Several contain explicit **unimplemented instruction** markers, unresolved calls or ambiguous conditional output. Some declarations and potential call relationships are visible, but the incomplete lifting is insufficient to establish retaliation conditions, precise attack-pattern shapes, slot mapping, AI scores or speed rules. These were **sample checks**, not full disassembly reviews. Do not convert uncertain output into claims.

## 4. Original implementation work packages (not yet implemented)

1. Define Deck of Doom's board/position schema, starting formation, reserve insertion, leader protection, legal target rules and exact turn sequence. The six named reference UI slots are evidence about an export, not a final rule.
2. Separate pure battle state from PC/mobile presentation; assign stable battle card IDs and expose a deterministic action/event stream.
3. Define an ordered, bounded trigger pipeline and status lifecycle. Prevent recursion loops; specify event snapshots, simultaneous deaths and replacement timing.
4. Preserve approved melee/ranged and elemental rules; add further outcomes only after deciding equations and writing tests. Do not inherit unexplained reference constants.
5. Implement meaningful legal target selection and readable multi-target previews only after the model supports genuine concurrent positions.
6. Model history as structured events; display combat feedback separately. Test pause, speed and autoplay against transitions and terminal state.
7. Make UI adaptive: PC first at 1920 × 1080; separately design touch targets and a phone layout for Godot 4.7. No portraits until requested.

## 5. Follow-up and coverage

- This pass completes **signature/body-stub review** of the 22 battle-module files and **signature review** of the 29 `IBattle*.cs` interfaces. It does not claim full comprehension or functional reconstruction.
- The repository also includes 19,409 ISIL and 15,443 alternative C# export files under `source-code/cpp2il_*`, plus a large `dump.cs`, other first-party modules and third-party libraries. These are not all reviewed. They may duplicate the same underlying classes; map equivalents before claiming coverage.
- Configuration work has begun: see `CONFIG_SOURCE_REVIEW.md` for 69 files and selected enum declarations. Continue with remaining configuration classes and interfaces before moving on to other code groups. The earlier deferral of asset inspection was superseded by the user; study images, audio and models alongside code.
