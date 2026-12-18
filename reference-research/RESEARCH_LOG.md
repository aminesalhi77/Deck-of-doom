# Deck of Doom — reference research notebook

## Purpose and ground rules

This is a continuing, evidence-based study of the user-provided `black_deck_re` repository, to inform an **original** Godot game. It is not a verbatim port, asset collection, or a substitute for gameplay testing. Do not copy the reference game's source, character designs, art, audio, branding or exact interface assets into Deck of Doom. Implement independently in GDScript using original assets.

`GAME_RULES.md` contains the rules already requested for Deck of Doom. Where reference metadata appears to suggest additional or different behavior, treat it as an observation or open design question—not an automatic change to those rules. Never treat decompiler placeholders as working source. Do not execute files from the reference archive.

**Target environment:** Godot 4.7, PC first, including CachyOS/Linux. Plan a separate usable phone layout later. Hero/unit portraits are deferred. Preserve original individual interface assets and separate world backgrounds; the main navigation belongs at the bottom.

## Source and reproducibility

- Repository: `game-ref` submodule, URL in `.gitmodules`.
- Studied reference commit: `16d344fad82b741779e8fe5505907d87e524aaca`.
- Current submodule is a pinned link; it may not be initialized locally. A temporary ZIP of that commit was accessed read-only, without extracting or executing the source. For future sessions, initialize the submodule if appropriate or obtain a fresh read-only archive of that **same commit**.
- Archive inventory: **54,641 files**, approximately **826 MB uncompressed**, including 15,070 Unity-script files, 34,868 source-code exports, 2,823 data files, 1,002 image files and 659 model files. Counts also include third-party libraries, duplicated decompiler output and non-code assets. Do not infer that every file is unique game logic.
- The first-party lexical catalog is `first-party-csharp-index.tsv` in this folder. It lists **4,341** `.cs` files under `unity-scripts/` whose top-level module is `BlackDeck` or begins `BlackDeck.`. It records relative path, byte size, SHA-256 and crude lexical counts. **The catalog is not a semantic review.** Lexical counts do not prove class structure or working method bodies.
- Current catalog statuses: **181 files signature/stub-reviewed, 2 generated metadata files reviewed, 85 files signature-reviewed, 28 partially reviewed, 1,074 declaration-indexed, and 2,971 metadata-catalogued only**. The review pass is incomplete; signature review is not semantic reconstruction. Separate class interfaces, exports and nested state-machine types may duplicate the same concept. See `BATTLE_SOURCE_REVIEW.md`, `CONFIG_SOURCE_REVIEW.md`, and `PROGRESSION_EQUIPMENT_LOOT_REVIEW.md` for file-by-file passes; `BROAD_CONFIG_AND_FEATURE_MAP.md` separately labels the machine-extracted declaration inventory.

### Evidence labels

- **Observed:** the cited exported file explicitly declares a field, interface, enum member or asset hierarchy. This establishes presence in the dump, not necessarily player-visible behavior.
- **Inference:** a plausible interpretation of declarations; unconfirmed until method logic, configuration or gameplay corroborates it.
- **Deck of Doom decision:** our own proposed or already-approved behavior; not a claim about the reference.
- **Unknown:** needs independent verification; never fill gaps by guessing.

Many decompiled C# classes have empty methods or default return values. They are reconstruction stubs, not proof that game functions returned those values. Some disassembly/ISIL is present but has not been comprehensively verified; runtime, downloadable configuration and server behavior may be missing. The reference game itself was not run during this pass.

## Pass 1 — battle and configuration architecture

### 1.1 Battle controller and turns

**Evidence:** `unity-scripts/BlackDeck/BlackDeck/IBattleLogics.cs`, `IBattleLogicsAI.cs`, `IBattleLogicsDelivery.cs`, `IBattleLogicsTrigger.cs`, `IBattleLogicsAutoplay.cs`.

**Observed:** The reference declares a central battle controller with separate field/board, move evaluation, effect delivery, trigger dispatch, utility and autoplay interfaces. Its interface exposes multiple turn counters, current teams, an optional random-first-side argument, pause/leave state, animation state and asynchronous actions. It names attacking and target cards separately for a move.

**Inference:** The system likely separates state transitions from presentation and can represent more than one candidate attacker or target. This does **not** prove precise turn order, selectable cards, attack timing, or how first player is chosen for any particular mode.

**Deck of Doom decision:** Keep game state and rule resolution in GDScript models separate from rendering; let the interface consume events. Maintain deterministic tests, explicit pauses and no actions after a final result. Current Deck of Doom has a simpler sequential single-front exchange; do not describe it as multiple active cards.

**Unknown:** start-of-battle deployment, exact action cadence, whether either side may act more than once per round, and the behavior of each game mode.

### 1.2 Board, reserves and positions

**Evidence:** `unity-scripts/BlackDeck/BlackDeck/IBattleLogicsFields.cs`; partial review of `unity-scripts/BlackDeck.Battle/BlackDeck/Battle/BattleLogicsFields.cs`, `BattleCardArray2D.cs`; hierarchy of `models/BattleWindow.glb`.

**Observed:** Interfaces distinguish teams, cards in deck, on board, cached, killed and started; they expose free-position counts, attack-pattern queries and target selection. The exported battle-window GLB contains 196 nodes and zero ordinary meshes; its named enemy and ally position groups each have six child positions, one named for the leader. It separately names deck counts and battle controls.

**Inference:** This is strong evidence of a positional battle UI and separate reserve concepts, but the six UI placeholders alone do not prove how many units may be active, which slots are filled first, whether leaders are always protected, or whether all modes use this layout.

**Deck of Doom decision:** Preserve the previously approved nine-card deck and hero-protection rules. Before implementing a board, specify independently: slot geometry; number of active units; hero location/protection; initial placement; replacement order; allowable selection; simultaneous deaths; and outcomes when queues empty. Cover each rule with deterministic tests. The current game uses one front per side and a queue.

### 1.3 Attack categories and patterns

**Evidence:** `unity-scripts/BlackDeck.Core/BlackDeck/ConfigEnums.cs` (targeted enum review), `IConfigCard.cs`, `IConfigAbilityModifyAttackPattern.cs`, `IBattleLogicsFields.cs`.

**Observed:** The exported attack-category enum names melee, ranged, flying and magic. An attack-pattern enum names a default pattern, cross, vertical line, horizontal line, random and all; card configuration exposes target count and pattern. A separate pattern-modification interface exposes an additional-target quantity.

**Inference:** These names suggest a data-driven set of targeting shapes, including multi-target attacks, and may imply effects can alter target count. Names do not reveal shape origins, legality, retargeting, damage division, retaliation, order or availability in a particular mode. `GAME_RULES.md` only commits our current game to melee/ranged and possible future multi-target patterns.

**Deck of Doom decision:** Do not silently add flying/magic categories or their behavior. Design original targeting policies only after board rules are agreed. Model requested pattern and affected slot IDs independently of visuals; test boundaries, protected heroes, empty slots and target elimination.

### 1.4 Card model, attributes and modifiers

**Evidence:** `IConfigCard.cs`, `IDeckCard.cs`, `IBattleCard.cs`, `IBattleCardState.cs`; partial review of `BattleCard.cs` and `BattleCardState.cs`.

**Observed:** Card configuration contains identity, faction, rarity, class, attack category/pattern/target count, Strength, stat modifiers and named ability slots. Runtime/deck interfaces distinguish base and modified values and expose level, rank, ascension, foil, equipment-related and other contributions. Battle-card state distinguishes current, initial and maximum Strength; it also declares current status/effect lists and concepts such as critical, accuracy, spell block, evasion, shield, stealth, resurrection and transformation.

**Inference:** There is a distinction between persistent card configuration, deck-level derived stats and transient combat state. Merely seeing a field does not prove its formula, cap, stacking rule or whether it is used in all modes.

**Deck of Doom decision:** Keep persistent card definitions, owned-card progression/equipment and per-battle state distinct. The current implementation uses a flat starting Strength and simple artifact modification; additional stats should not be treated as implemented. Avoid unnecessary complexity until their rules and UI are designed.

### 1.5 Effects, ability triggers and targeting

**Evidence:** `IConfigAbilityBase.cs`, `IBattleCardAbilityBase.cs`, `IBattleCardEffect.cs`, `IAbilitiesTargetTags.cs`, `IBattleLogicsTrigger.cs`, `IBattleLogicsDelivery.cs`; targeted enums in `ConfigEnums.cs`.

**Observed:** Configured abilities declare possible trigger categories, target categories/filters/priorities, tags, values, duration, chance, limits and death-removal metadata. Effects expose owner, source and target references and duration-related metadata. Trigger names include battle start, spawn, death, before/after attack/defend, kill, damage and turn-related phases. Target categories include self, source, allies, enemies and neighbor concepts. Priority labels include random and highest/lowest variants of certain Strength/power measures.

**Inference:** A data-driven event → target selection → effect pipeline is plausible. A type name or property does not establish which trigger runs first, how probabilities combine, when durations expire, or whether targets are snapshotted.

**Deck of Doom decision:** Develop a small explicit event model first, with typed owner/source/target IDs, event timing and bounded trigger processing. Define our own deterministic ordering and seeded random source. Record effect duration/refresh/stacking and source death rules. First preserve our existing four elements and Regenerate behavior; add new mechanics only with tests and UI explanations.

### 1.6 Damage reporting and candidate move evaluation

**Evidence:** `IBattleCardDamageInfo.cs`, `IBattleMoveResult.cs`, `IBattleLogicsAI.cs`, `IBattleLogs.cs`.

**Observed:** A damage result type exposes a numerical value plus flags named evasion, block, parry, critical and tank armor. The move-result interface holds an attacker, target and several balance/result values. The AI interface exposes candidate moves and a best move. Battle log interfaces name attacks, deaths, revivals and applied effects.

**Inference:** Results and AI scoring are represented as concepts distinct from presentation. It is not possible to derive probabilities, damage math, score weights, exact logging guarantees or enemy strategy from signatures alone.

**Deck of Doom decision:** Add structured damage/action events and human-readable history before adding probabilistic mechanics. Keep an AI evaluator optional and isolated. Current attacks have deterministic melee retaliation and ranged no-retaliation as stated in `GAME_RULES.md`.

### 1.7 Campaign configuration

**Evidence:** `IConfigCampaignChapter.cs`, `IConfigCampaignStage.cs`, `IStageCardsConfig.cs`, `ICampaignStages.cs`, `IFeatureCampaignChapter.cs`; partial review of `CampaignChapter.cs`, `CampaignStage.cs`, `StageCardsConfig.cs`.

**Observed:** Chapter interfaces expose level IDs plus separate background, image and banner identifiers. Stage data declares a stage identifier, a random-position flag, enemy-card configuration and two fields named for star thresholds. Encounter-card configuration declares level, count, rank, ascension, optional stat modifiers and a leader flag. Chapter-progress interfaces expose reached/complete queries by difficulty.

**Inference:** Data likely separates chapter presentation, encounter composition and player progress; star thresholds may influence stage ratings. The declarations do not establish exact rating conditions, rewards, number of stages, unlocking order or whether random positions are actually used in all stages.

**Deck of Doom decision:** Keep campaign-node location, biome/background, encounter, unlock requirement and rewards in separate original data. At the time of this research the three sequential stages and initial rewards were provisional; the later six-stage implementation is also provisional. Later biomes should be honestly marked locked until playable.

### 1.8 Visual composition, effects and map layers

**Evidence:** partial review of `BattleWindowFields.cs`, `BattleWindowLogic.cs`; GLB node-hierarchy inspection of `models/BattleWindow.glb`, `models/BattleCardBaseUI.glb`, `models/MapWindow.glb`; user-supplied battle screenshot.

**Observed:** The exported battle hierarchy names allied/enemy positions and deck counts, an event bar, autoplay and speed controls, and effect/arrow layers. The card hierarchy names rarity/glow/effect-related nodes. The exported map hierarchy names scroll content, water/island layers, a stage panel, dots and arrows. These files are exported UI node trees with no ordinary meshes in the sampled GLBs, not necessarily reusable 3D scenes or complete visual screens.

**Inference:** The reference likely uses layers and separately controlled feedback rather than one static screenshot. Node names alone cannot establish precise animation timings or appearance.

**Deck of Doom decision:** Use original individually reusable UI art, layers and authored effects. Keep PC bottom navigation, readable battle feedback, atmospheric motion and reduced motion. No hero/unit portraits for now; do not reuse reference art or layout pixels.

## Current Deck of Doom gap assessment

Checked current `scripts/battle.gd`, `scripts/game_state.gd`, `scripts/desktop.gd` and `scripts/hub.gd` on this branch:

- Battle is a single-front model with eight sequential units, a protected hero, four initial elemental effects, one Regenerate passive and a bounded event history. It is **not** a multi-position battlefield.
- Deck/card data and artifact bonuses are currently hard-coded dictionaries, not a general progression/configuration pipeline.
- At that research checkpoint the campaign had three stage definitions and sequential first-clear rewards; it has since grown to six. Broader modes and content remain incomplete.
- Current desktop scene is a 1920 × 1080 design and the inherited portrait hub exists separately; assess the current branch directly before assuming that any earlier unmerged concept or enhancement is present.
- No user-facing character or hero portraits should be added for this research pass. The current branch's appearance and feature status need a fresh audit before further changes.
- `project.godot` currently declares Godot 4.2 compatibility; the requested development target is **Godot 4.7**. Engine compatibility and tests must be checked with 4.7 on a future implementation pass; earlier 4.2 tests cannot establish 4.7 compatibility.

## Open questions and evidence required

1. How many units start simultaneously and which card occupies each position? Need gameplay footage or independently validated configuration/runtime behavior.
2. What is the exact turn scheduler and tie-breaking policy? Need reliable method reconstruction and observed battles.
3. How do multiple targets, retaliation and simultaneous deaths interact? Need explicit rules and test cases.
4. How are effects blocked, refreshed, stacked, expired, dispelled and attributed when sources die? Need effect configurations and runtime examples.
5. How are hit chance, critical, evasion, armor and suppression computed? Declaration names alone are insufficient.
6. How are stage stars, unlocks, chapter progress and rewards calculated? Need real configuration and verified gameplay; the sampled banner JSON is a Unity sprite record, not stage configuration.
7. Which behavior is local versus server-controlled, and which assets/configurations are absent or downloaded? Need network/configuration audit without exposing credentials or running untrusted scripts.
8. What mobile interaction/layout adapts the PC game without tiny controls? Requires dedicated UI design and testing.

## Resume checklist — say `c` to continue

- [x] Verify pinned archive inventory and mark its limitations.
- [x] Catalog first-party C# metadata; index is **not** a claim of 4,341 semantic reviews.
- [x] First targeted pass: battle controller, board interfaces, selected enums, cards, effects, campaign and sample UI hierarchies.
- [x] **Battle pass:** reviewed 22 `BlackDeck.Battle` C# files at signature/stub level and 29 related interfaces individually. Sampled selected ISIL; actual algorithms remain unresolved. Details and caveats: `BATTLE_SOURCE_REVIEW.md`.
- [x] **Configuration pass:** reviewed 69 card, ability, deck and campaign config files at declaration/stub level and selected enums; see `CONFIG_SOURCE_REVIEW.md`. Actual numeric data and algorithms remain unverified.
- [x] **Progression/equipment/loot config pass:** reviewed 52 additional configuration files at declaration/stub level. See `PROGRESSION_EQUIPMENT_LOOT_REVIEW.md`; concrete values and runtime behavior are still unknown. Added detailed design/evidence distinctions to `GAME_RULES.md` section 10.
- [x] **Broad declaration pass:** mechanically mapped the 243 remaining first-party config files and 66 related interfaces; individually interpreted 17 interfaces, sampled selected feature ISIL, and expanded `GAME_RULES.md` section 11. Mechanical declaration mapping is not full source review.
- [x] **Data progression pass:** reviewed seven `DataFeatureCard*`, deck, resource and stats files at signature/stub level; see `DATA_PROGRESSION_REVIEW.md`. Actual formulas remain unresolved.
- [x] **Request/state pass:** individually reviewed 17 request, result, handler and state-model files; sampled selected ISIL and recorded evidence in `REQUESTS_AND_STATE_REVIEW.md`; expanded `GAME_RULES.md` section 12.
- [x] **Feature/data declaration map:** mechanically indexed 827 additional `BlackDeck.Feature`/`BlackDeck.Data` files. This is not semantic review; see `FEATURE_AND_DATA_DECLARATION_MAP.md`.
- [x] **Deep board/feedback pass:** cross-checked GLB node objects, UI position arrays, combat placement/target signatures, animation hooks and selected ISIL; traced current GDScript and existing tests. `BATTLE_BOARD_AND_FEEDBACK_DEEP_DIVE.md` records what is established, what is not, and a test matrix; `GAME_RULES.md` section 14 summarizes it. Follow-up traced card tap/press and move-check declarations and sampled their incomplete ISIL. Four more files received individual signature/stub review and two were marked partial in that follow-up.
- [x] **Card/progression/equipment deep pass:** cross-checked current enums, card-instance/config interfaces, model/feature signatures and selected ISIL. Created three dedicated rules documents under `rules/`, added `GAME_RULES.md` section 15 and `CARD_PROGRESSION_EQUIPMENT_DEEP_DIVE.md`; current `game_state.gd` limitations are explicit. Sixteen enum/interface files received signature review and nine data/feature files were marked partial.
- [x] **Ten connected card-system pass:** reviewed summon, fragments, collection, decks, caps, traits, foil, fusion, auto-equip and conversion across interfaces and selected config/request declarations. Added `TEN_CARD_SYSTEMS_DEEP_DIVE.md`, `rules/CARD_ACQUISITION_COLLECTION_AND_MASTERY.md`, updates to the other three rules modules and `GAME_RULES.md` section 16. Nine interfaces and two small request types were individually reviewed; fifteen config files received partial review.
- [ ] **Next passes:** trace actual card-upgrade/equipment, summon and fusion transaction code and serialized table provenance, including RNG and validation; continue battle input and non-portrait asset/VFX/audio study. Reconcile current left rail/portrait mismatch before implementation is described as compliant. Record unknowns and honest review levels.
- [ ] Trace code loading and schema for actual configuration/serialized data; distinguish Unity sprite metadata from gameplay config and identify missing or remotely loaded data. Study non-code resources in parallel as now requested; distinguish metadata from close review.
- [ ] Study card collection, deck builder, leveling, star/evolution, ascension, skills, foil and factions.
- [ ] Study equipment, accessories, sets, upgrading, currencies and economy.
- [ ] Study campaign map, stage composition, unlocks, ratings and rewards.
- [ ] Study dungeon, tower, arena, guild and other modes separately, distinguishing UI declarations from implemented behavior.
- [x] **Initial visual pass:** per the user's latest request, started assets/UI/VFX alongside the ongoing code review. Inventoried 1,742 image/model/audio/font files, extracted 10 UI GLB hierarchies, reviewed eight UI C# declaration sets, and documented observations and uncertainties in `VISUAL_INTERFACE_AND_ASSET_REVIEW.md`; `GAME_RULES.md` section 13 holds the project-facing detail.
- [ ] Continue source study and in parallel inspect non-portrait UI/environment assets, VFX, animation, models, sound and accessibility; use original assets only. Do not claim motion or audio was observed when only metadata was inspected.
- [ ] For every accepted Deck of Doom mechanic, write an original GDScript design and tests; keep unresolved items out of authoritative rules until decided.
- [ ] Validate future changes using Godot 4.7; run graphical tests separately from headless tests.
- [x] **Twenty-question cross-system pass:** re-read combat, equipment, mode, rewards, resource, auto-battle and UI interfaces and wrote `TWENTY_RESEARCH_QUESTIONS.md`, separating declaration evidence from behavior and unresolved questions. Six newly individually inspected interfaces/config interfaces moved to signature review; previously reviewed files retain their established levels. This is not a complete implementation or asset review.
- [x] **C# battle-flow translation pass:** inspected battle field, card identity, move result, AI, delivery, autoplay, window and animation interfaces, nested position and async-state-machine declarations, selected stub bodies, and sampled ISIL files. Added `CSHARP_BATTLE_FLOW_TO_GDSCRIPT.md` with evidence, unknowns, comparison against current GDScript, proposed architecture, migration slices and acceptance tests; linked section 18 of `GAME_RULES.md`. Async method declarations and stub bodies do not establish actual call order.
- [x] **Summon and characters pass:** examined summon request/result, config, UI, handlers, fragment recipe declarations, card schema/enums, owned/deck character interfaces and summon asset filenames. Scanned top-level keys in 2,758 `data/*.json` files (not a nested/bundle search), sampled two sprite metadata files and one localization file. Added `SUMMONING_AND_CHARACTER_RESEARCH.md` and `GAME_RULES.md` section 19; actual roster, probabilities and transaction guarantees remain unverified.
- [x] **Character visual and stats pass:** visually inspected 18 individual portrait assets (including three in the preceding image-test turn) and a spritesheet; documented human, creature, construct and object variety, with image observations separated from gameplay claims. Reviewed card UI, HP/strength/attack and equipment attribute/set declarations in `CHARACTER_PORTRAITS_AND_COMBAT_STATS.md`; added `GAME_RULES.md` section 20. A shape scan is not a roster count; no actual per-character stats were recovered. The prior image comparison was skipped, so no candidate was saved or approved.
- [x] **Ability/equipment/VFX deep batch:** enumerated the complete `AbilityType` enum, mechanically scanned ability-config subclass declarations (not full semantic implementations), individually reviewed selected generation/upgrade/request interfaces and battle FX declarations, and visually inspected eight reference texture images. Created `ABILITIES_EQUIPMENT_AND_VFX_DEEP_DIVE.md` and `GAME_RULES.md` section 21. Actual character ability assignments, values, execution order, VFX playback and audio remain to be verified.
- [x] **Part 1: character configuration provenance and application:** inspected config container/global/module/serializer declarations, card data/ascension and selected ISIL method headers; recursively searched 2,758 parsed JSON files for seven exact keys and sampled byte-file metadata. Wrote `CHARACTER_CONFIGURATION_AND_DECK_OF_DOOM_PLAN.md`, including evidence, limitations, our current-code gaps, proposed schema, v3-save migration and tests. Individually reviewed five additional signatures and five partially reviewed files. No runtime call order, actual roster/stats or server origin established; no gameplay code or Godot test changed/run.
- [x] **Part 2: ability execution:** re-read ability/effect/trigger/delivery C# interfaces and classes and inspected selected ISIL getter, turn, duration and limit sections. Recorded narrow pause/turn observations and unsupported comparison instructions without claiming a complete formula. Added `ABILITY_EXECUTION_AND_DECK_OF_DOOM_PLAN.md`, project execution model, compatibility notes and test gates, plus `GAME_RULES.md` section 23. Character-specific ability values and end-to-end ordering remain unknown; no gameplay code or Godot tests changed/run.
- [x] **Part 3: equipment execution and application:** inspected item/attribute/slot/rarity, generation/upgrade/set/request and UI declarations, sampled primary/secondary lookup and handler ISIL, and recursively searched 2,758 JSON files for eight specific equipment keys. Added `EQUIPMENT_EXECUTION_AND_DECK_OF_DOOM_PLAN.md`, current-state comparison, recoverable transaction and v3 migration proposals and `GAME_RULES.md` section 24. Reference numbers/handler behavior remain unresolved; no gameplay code or Godot tests changed/run.
- [x] **Part 4: summoning execution:** reviewed normal summon config/index/event/request/result, fragment and gods-related APIs, UI declarations and selected ISIL with unsupported-instruction counts. Added `SUMMON_EXECUTION_AND_DECK_OF_DOOM_PLAN.md` with evidence limits, original probability examples, versioned pool/guarantee design, recoverable transaction/reveal plan, v3 migration sequencing and extensive tests; linked `GAME_RULES.md` section 25. Actual pools, rates, guarantees, per-card odds and handler order remain unverified. No gameplay code changed or Godot tests run.
- [x] **Part 5: battle behavior:** re-read battle field/controller, array, AI and input declarations, inspected named sections of AI/placement/end-state ISIL (recording unsupported instructions), and checked two GLB node hierarchies. Added `BATTLE_MECHANICS_AND_DECK_OF_DOOM_PLAN.md`, current-code comparison, topology/command/resolution/presentation proposals and detailed test matrix; linked `GAME_RULES.md` section 26. Positions, turn order, targets, damage and victory remain unverified. No gameplay code changed or Godot tests run.
- [x] **Part 6: battle presentation:** re-read battle FX/animation/card/pool interfaces, inspected six GLB node hierarchies and 54 audio file magic bytes, and checked 11 RIFF files (zero size fields; durations only conditional from repaired in-memory header, no audio playback). Added `BATTLE_PRESENTATION_VFX_MOTION_AUDIO_PLAN.md`, original event-based GDScript/FX/audio and accessibility plan and `GAME_RULES.md` section 27. Actual reference motion/sounds not observed; next research is screen layout, transitions and navigation edges. No gameplay code or Godot tests changed/run.
- **Interface/navigation first pass:** inspected reference main-menu/window/buttons/animation/feature declarations and documented `INTERFACE_LINKS_AND_DESKTOP_NAVIGATION.md`; click method names are candidate links, not verified runtime edges. Created three original navigation icon candidates (unintegrated due to opaque backgrounds); changed desktop navigation from left rail to bottom and replaced portrait drawing with blank framed placeholders. Updated desktop smoke-test coordinates. Godot 4.7 and graphical verification are still required; the rest of the desktop layout retains a left margin and should be redesigned, not described as finished.
- **PC hub follow-up:** produced 256px transparent derivatives of the four navigation icons and an alpha fog overlay; wired them to desktop navigation/world, widened the world view and centralized world-marker coordinates for rendering and click/hover. The inventory source had a white background despite the prompt; its separate near-white key and all masks need graphical review. Added smoke checks for the world marker and bottom-world link; not executed. Godot 4.7 stable source was downloaded after official binary access failed with TLS EOF. A rendererless source build exceeded a 30-minute command limit and was stopped; no 4.7 executable or runtime results were obtained. Even a successful rendererless build would not establish visual quality.
- **Godot 4.7 verification and desktop alignment:** resumed and completed a custom rendererless Godot `4.7.stable` source build. Headless asset import included the GLB, and revealed two desktop GDScript inference errors, fixed with explicit types. Desktop, hub, battle and progression smoke tests and a short headless launch passed after changes. Import logged missing-fontconfig errors from the deliberately minimal build; no graphical/audio/real-Linux-renderer validation. Centered non-world desktop page content using a shared draw offset and corresponding pointer/hover conversion, kept bottom bar/dialogs fixed, moved battle result above the bar, and expanded desktop smoke checks. This does not certify final layout or accessibility.
- **Playable battle action:** added original Guard choice to current one-front-card battle and desktop controls, documented exact guard/frost/DOT/retaliation/expiration semantics as project rules rather than reference behavior in `GAME_RULES.md` §28. Expanded battle and desktop smoke tests; no save schema change. This is not yet the planned multi-slot board or targeted abilities.
- **Combat and native FX foundation:** added GDScript swap-with-next-reserve action, desktop button/shortcut, frost/status/invalid-action handling and tests; documented original project semantics in `GAME_RULES.md` §29. Added isolated C++17 impact-burst core and standalone test. Native core is not a GDExtension and is not yet visible in-game. Godot 4.7 rendererless battle, desktop, hub and progression suites passed; graphical validation remains outstanding.
- **Native GDExtension:** pinned official godot-cpp at `7d69bf214ce5f4bd2a75ce9047f606bdd536e679`, built an included Linux x86-64 Godot 4.7 extension and bound the original native impact effect to the desktop attack cue; battle logic remains GDScript. Native extension and desktop integration smoke tests passed in rendererless 4.7; fresh headless import succeeded. An earlier cached editor import aborted at shutdown, and the minimal editor logs missing fontconfig. No graphical or physical-target validation.
- **Save protection and playable swap feedback:** implemented same-directory temp-write/rename, non-overwrite protection for invalid/newer saves and desktop warning, plus next-reserve preview from a copied battle snapshot. Added failure-injection/corrupt/future-save tests and reserve-copy test. Six smoke suites passed on a freshly compiled rendererless Godot 4.7; its headless editor import logged missing fontconfig support. In-memory transaction rollback, backups, concurrency and power-loss guarantees remain unimplemented; no graphics validation.
- **Living-world first pass:** visually inspected two existing backgrounds; old left has a dark line/smeared edge and the pair is not proven continuous. Kept both originals, created two separate moonlit candidate backgrounds and removed duplicate moon from the second, generated isolated cloud/ray source images and transparent derivatives. Added a leading-edge alpha blend, overlapping page geometry, transparent cloud/ray layers and local warm glows. C++ `DeckAtmosphereEffect` computes bounded visual drift/light and respects reduced motion; game logic remains GDScript. Godot 4.7 headless import and native/desktop/hub/battle/progression/save tests passed. No graphical renderer, visual approval or confirmed seamless scenery; no lightning or full 3D light in this pass.
- **World follow-up:** inspected a temporary ImageMagick midpoint composition (not a Godot render or merged asset); the corrected alpha blend removed the diagnostic's white flattening artifact but geography remains approximate. Added bounded C++-driven ember samples and clipped transparent sprites, disabled by reduced motion. Desktop tests now exercise left/right drags and viewport coverage at 21 offsets; native tests check bounds/invalid indices/reduced motion. Godot 4.7 rendererless tests and standalone native core test passed. No actual GPU, animation or user-acceptance validation.
- **Water effect follow-up:** inspected the two candidate background images with temporary marker diagnostics, then added small bounded C++-driven river glints anchored in image coordinates, clipped to panel and viewport, and static under reduced motion. Native tests cover motion, opacity and invalid indices; desktop test covers image-anchor mapping during pan. Godot 4.7 rendererless six-suite tests and standalone C++ core passed. No Xvfb/display server or usable GPU graphics backend was found; diagnostics are not rendered gameplay and water is not a fluid simulation.
- **Local light refinement:** selected warm window clusters in both original candidate panels, anchored nine transparent glows in image coordinates and added individual low-contrast C++ intensity curves plus a secondary cloud layer. Reduced-motion lighting is stationary. Native tests verify bounds/independence, desktop tests verify image-space positioning while panning; six rendererless 4.7 suites and standalone C++ test passed. Real appearance, contrast and performance remain untested; lights are not physical simulation.

### Save transactions and victory retries

Lineup edits (including order), equipment, upgrades, reduced-motion settings and victory progress roll back in memory if saving fails. A failed victory remains pending and may be retried without double payment; desktop asks before discarding it, while the experimental phone screen prevents leaving via back or Escape until it is saved. Pending rewards are held in memory only and are lost if the game exits before a successful save. Smoke tests inject a failed save replacement and exercise rollback, retry, duplicate claim prevention and navigation. The test harness now tracks failures rather than allowing a later success exit to hide them. This does not provide fsync, concurrent-writer safety, recovery of a corrupt save, or crash-proof pending rewards.

- [x] **Deck/Summon/Market implementation pass:** followed `SUMMON_EXECUTION_AND_DECK_OF_DOOM_PLAN.md` §9 sequencing for steps 1–4 — versioned ownership catalog with instance-free duplicate policy (definition IDs, refunds), a versioned original banner config with disclosed integer weights and an explicit per-batch ten guarantee, a snapshot/save/rollback transaction with committed receipts, and one/ten reveal UI playing only saved receipts with history recovery. Fragments (step 5) remain unimplemented by design. Save migrated v3→v4 with validation. Three new suites cover exact/boundary funds, guarantee seams, duplicate refunds, rollback and migration. No reference rates were guessed as facts; all values are marked provisional in `GAME_RULES.md` §30.
