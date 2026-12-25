# Deck of Doom — Game Rules & Mechanics

This document records the gameplay design for Deck of Doom. The mechanics are a Black Deck-style reference; the game's artwork, interface, names and assets must remain original.

**Status:** This document mixes design targets, implementation history and current source facts; a heading or past-tense note is not proof of live behavior. Sections 1–7 are project design targets, not proof of exact Black Deck rules or completed implementation. Their values need independent verification or an explicit project decision.

> **Current-code reconciliation (2026-12-15):** The active PC battle in `scripts/battle.gd` is six field cards plus three reserves per side; the player selects a living friendly card and then an occupied enemy card, with no combat action buttons. The enemy responds automatically. The code permits selecting any occupied enemy slot, including the hero, and ends only when a side has no living field cards or reserves. The older hero-protection/hero-defeat target in §1 is therefore unresolved against code; no gameplay change is made here. The desktop Summon route calls `summon_on_banner()` and spends tokens on four unit-pool banners; `summon()` remains a separate legacy coin API. The hero-only banner in `PASS10_PLAN.md` §C is not implemented. The single-front Guard/Swap sections (§§28–29), formation/action-button section (§31), and historical coin-summon subsection under the duplicate §30 heading are retained as history, not live rules. The separate §30 save-protection section remains current, but its next-reserve/Swap preview is historical. The feature in this pass is presentation-only.

## Detailed rules by system

The companion documents expand this file; existing project targets remain provisional where source behavior is unverified. If a question remains open, do not treat a suggested policy or example as an approved final rule.

- [Cards, rarity and progression](rules/CARDS_RARITY_AND_PROGRESSION.md) — identity, XP, rank, evolution, ascension, foil, stats and transaction tests.
- [Card abilities and effects](rules/CARD_ABILITIES_AND_EFFECTS.md) — slots, triggers, targeting, duration, status and complex effect lifecycles.
- [Equipment and sets](rules/EQUIPMENT_AND_SETS.md) — slots, accessories, item identity, stats, set thresholds, upgrades and tests.
- [Dungeons and rewards](rules/DUNGEONS_AND_REWARDS.md) — reference shape, playable wing slice,
  progression, rewards, and open currency sinks.
- [Audio and sound effects](rules/AUDIO_AND_SFX.md) — original procedural music, playback,
  sound cues, settings, and verification status.
- [Card acquisition, collection and mastery](rules/CARD_ACQUISITION_COLLECTION_AND_MASTERY.md) — ten linked systems, design questions and acceptance tests.
- [Research log](reference-research/RESEARCH_LOG.md) and [card/equipment source deep dive](reference-research/CARD_PROGRESSION_EQUIPMENT_DEEP_DIVE.md) — evidence, limitations and next steps.

## 1. Core combat

- Fast, turn-based tactical card combat. Positioning and stat math matter more than mana curves.
- Each deck contains **9 cards: 1 Hero and 8 regular units**.
- **Strength is both attack damage and HP.** There is no separate attack/health stat.
- When a unit's Strength reaches 0, it dies. The next card from the deck automatically replaces it on the board.
- Enemy units must be wiped out before their Hero can be attacked.
- The player who loses their Hero loses. In PvE, running out of all cards also causes defeat.

### Attack types

- **Melee (sword):** Deals damage but takes counter-damage equal to the target's Strength.
- **Ranged (bow/staff):** Deals damage without taking retaliation damage.
- Attack patterns may hit one target, cleave, or hit two or more cards at once.

## 2. Elemental effects

A card that carries an elemental effect is **immune to that same effect**.

| Effect | Behavior |
| --- | --- |
| Frost | Freezes the target, preventing it from acting for a set number of turns. |
| Fire | Burns the target, dealing damage over time. |
| Poison | Poisons the target, draining Strength each turn. |
| Lightning | Shocks/silences the target, disabling passive abilities for a duration. |

Cards may deal pure physical damage without an elemental effect.

## 3. Rarity and stars

| Rarity | Starting stars |
| --- | --- |
| Common | 1 |
| Uncommon | 2 |
| Rare | 3 |
| Epic | 4 |
| Legendary | 5 or 6 |

- Higher rarity means better base stats and more passive skill slots.
- **Maximum level = 10 × current stars.** A 3-star card maxes at level 30; a 6-star card maxes at level 60.
- Lower-star cards can evolve to gain more stars.
- Mythical rarity is noted for top-tier gear/artifacts in recent reference updates; it is not assumed to be a card rarity here.

## 4. Factions and abilities

- There are **10 factions**, including Swamp, City, Island, Mountain and Wasteland.
- Factions do not grant stats by themselves; Hero abilities and faction synergies revolve around them.
- Hero and unit cards can have passive abilities depending on rarity.

Examples:

- **Faction buffs:** Increase the Strength of allied cards from the same faction, such as +15% to all Swamp allies.
- **On-attack / on-kill buffs:** Buff random allies when the card attacks or gets a kill.
- **Debuffs and control:** Lower enemy Strength, taunt attacks, silence, or heal the card every turn.

## 5. Gear: artifacts and accessories

- Each card has up to **9 gear slots: 6 Artifact slots and up to 3 Accessory slots**.
- Cards below 5 stars receive only **1 Accessory slot**.

### Artifacts

- Provide flat stat boosts and percentage Strength increases.
- Belong to sets; full or partial set bonuses unlock extra effects.
- Set bonuses may grant an elemental effect, such as Frost, to a card that does not normally have one.
- Upgrade with coins; high-tier upgrades past +16 through +24 also require Mithril.

### Accessories

- Faction-locked gear that grants additional Strength.

## 6. Card progression

1. **Leveling:** Feed XP potions or sacrifice unwanted cards to gain levels.
2. **Evolving / star-up:** At maximum level, sacrifice cards of the same star rank or Ham food cards to add a star. The card resets to level 1 with a higher stat ceiling.
3. **Ascending:** Once per star, spend materials for a large permanent increase to base Strength. Common cards cannot ascend.
4. **Skill upgrades:** Feed duplicate copies of the exact same card or Skill Tomes to improve passive abilities.
5. **Foil upgrade:** Adds a holographic visual glow plus bonuses to Strength and Crit Chance.

## 7. Game modes

- **Campaign:** 48 chapters and 300+ stages, including Epic Bosses.
- **Dungeons:** The first playable slice has four elemental wings with three sequential rooms each.
  First clears pay 45/65/85 coins; replays pay 25 coins; the first clear of each final boss grants
  5 gems and one unique themed relic (or 100 fallback coins if that set is exhausted). This is an
  explicit project balance choice, not a recovered Black Deck rate. No energy gate or gem spending
  sink is implemented yet; Soul Stones remain a future economy decision. See [Dungeons and
  rewards](rules/DUNGEONS_AND_REWARDS.md).
- **PvP Arena:** Fight other players' decks, climb ranks and earn medals. Medals buy permanent account-wide faction buffs in the Town Hall.
- **Treasure Tower:** Daily climb with traps, power-ups and escalating loot.
- **Guilds and bosses:** Daily Guild Bosses and Guild Wars.

## 8. Implementation direction

- Build incrementally, one part at a time.
- Use **GDScript** for gameplay and game logic.
- Reserve **C/C++** for VFX, visual effects and performance-sensitive systems where it is useful.
- Keep all artwork, logos, interface assets, music and sound effects original; do not copy Black Deck assets.

## 9. Reference research and implementation decisions

Ongoing source-analysis notes and an explicit review backlog are in `reference-research/RESEARCH_LOG.md`; the C# file inventory is `reference-research/first-party-csharp-index.tsv`. These observations are research, not automatically adopted game rules. Continue to follow the approved rules above and document new design decisions before implementation. Target Godot 4.7, with PC first and a separately designed phone interface later. Do not add hero or unit portraits until requested.


## 10. Detailed mechanics and reference-evidence register

This section preserves both our design direction and what the source exports actually demonstrate. **Project target** means an existing plan in this document, not verified reference behavior. **Source observation** means a declaration or data shape exists; decompiled default-return bodies are not reliable behavior. **Open** means no exact reference rule has been recovered and no additional implementation rule should be silently invented. The complete file-by-file evidence is in `reference-research/BATTLE_SOURCE_REVIEW.md`, `reference-research/CONFIG_SOURCE_REVIEW.md`, and `reference-research/PROGRESSION_EQUIPMENT_LOOT_REVIEW.md`.

### 10.1 Battle participants, deck and positions

- **Project target:** a deck with one Hero and eight units, automatic replacement, protection of the Hero while enemy units remain, and defeat when the Hero dies. Exhaustion is a PvE loss condition as described in section 1.
- **Source observation:** battle declarations distinguish ally/enemy teams, field positions, decks, caches, killed cards and leader-related slots. `BattleCardArray2D` and battlefield targeting methods imply positional structures, but do not prove starting layouts or legal positions. `DataDeckDefault` declares starting card IDs and a leader ID; it does not declare a universal deck-size rule.
- **Open:** number of simultaneously deployed cards, row/column geometry, whether Hero protection has exceptions, reserve order, duplicate-card restrictions, setup order and edge cases when a Hero and other cards die together. A `godDeckPosition` editor range in stage configuration is specific to that field, not evidence of a universal six-slot board.
- **Implementation direction:** separate immutable card definitions from uniquely identified battle instances. Keep each team's board and reserve explicit, and validate placement before generating a legal move. A reference signature is not permission to hard-code an unverified board layout.

### 10.2 Turn, attack and death resolution

- **Project target:** turn-based combat with Strength serving as both current combat durability and attack power. A card at zero Strength dies. Melee and ranged behavior follow section 1 as a design target.
- **Source observation:** the reference exposes initial, maximum, current and modified Strength; damage outcomes include named evasion, block, parry, critical and armor flags. It has attack, defend, death, spawn and other trigger interfaces, plus targeting and effect-delivery subsystems. It also declares attack categories Melee, Ranged, Flying and Magic, and patterns Default, Cross, LineVertical, LineHorizontal, Random and All.
- **Open:** exact damage and critical formulas, which Strength value is snapshotted for retaliation, flying/magic rules, pattern geometry, who acts first, how cards are selected, legal target priorities, timing of counters and simultaneous deaths. The C# method bodies are stubs and sampled ISIL contains unsupported instructions. Therefore these names do not validate the current proposed retaliation formula.
- **Implementation direction:** before implementing advanced combat, specify the action lifecycle, state snapshots, damage/mitigation, death processing, replacement, victory checks, trigger ordering and tie handling in executable tests. Keep resolution independent from animations and visual callbacks.

### 10.3 Abilities, targeting and effects

- **Project target:** passive skills, faction interactions, healing, buffs, debuffs and on-attack/on-kill effects, with the four elemental concepts in section 2. Same-element immunity is currently a project target, not independently established by the reviewed source.
- **Source observation:** ability configuration includes trigger categories, target type/count/filter/priority/tags, probability-related settings, usage limits, turn limits, duration and duration category, value and value type, suppression and mirroring. Card configuration has attack, two passive and leader ability lists, organized in level/ascension bundles. This describes expressiveness, not an actual list of active abilities or their precise rules.
- **Open:** whether effects stack, refresh or replace; when duration ticks; how accuracy, chance and resistance interact; whether target tags are AND/OR; how limits reset; how passive disabling interacts with already-applied effects; and what happens if the source dies.
- **Implementation direction:** represent each effect with source, target, value, duration, tags and an explicit removal policy. Resolve triggers through a bounded deterministic event queue; document and test recursion limits and same-event ordering. Do not assume that zero limits mean unlimited or disabled without defining it.

### 10.4 Summoning, control, transformation and resurrection

- **Source observation:** separate config types expose a summoned card/source/count, an opposing-side option, deck permission and skill inheritance; transformation exposes a target form and skill/effect/damage inheritance options; change-control exposes exchange/deck fields; resurrection exposes a turn-related parameter. Their declarations alone do not prove how any of these work.
- **Open:** when and where a card enters, ownership after control changes, temporary versus permanent transformation, duplicate IDs, what survives death or transformation, and how resurrected units interact with a full board. These are not yet adopted mechanics beyond any explicit project targets above.
- **Implementation direction:** design these as independently testable state transitions after baseline combat is stable. Show ownership and temporary state clearly; prevent invalid references and infinite summon/revive cycles.

### 10.5 Progression and card configuration

- **Project target:** rarity, stars, level caps, evolution, ascension, skill upgrades and foil as described in sections 3 and 6. All numerical limits and costs remain design assumptions until validated or deliberately finalized for Deck of Doom.
- **Source observation:** card configuration has rarity, rank-related progression references, attack/class types, base and modifier stats, ability bundles and ascension data. Upgrade configuration exposes level-XP and sacrifice-price lists, evolution/ability-upgrade prices, ascension and soul-craft prices, and level-cap query signatures. Ascension data declares a Strength multiplier and several combat-stat modifiers.
- **Open:** actual XP curves, maximum levels, rarity/star mapping, required materials, duplicate handling, reset behavior, stat formulas and the meaning of individual ascension values. A list or field declaration does not supply the values or prove the formulas in sections 3 and 6.
- **Implementation direction:** put progression tables in versioned project-owned data, validate costs and max levels, preview irreversible sacrifices, and save changes atomically. Do not consume materials or delete cards on a failed validation.

### 10.6 Equipment and sets

- **Project target:** artifacts and accessories with set bonuses and upgrades, as described in section 5. The proposed slot counts, rank locks, faction restrictions and Mithril thresholds are not confirmed by this source pass.
- **Source observation:** equipment configuration references a configurable maximum slot count, locked-slot data, rarity, stat generation, weighted item generation and set definitions. A set can declare a count-to-bonus, equipment effects and abilities. Pricing tables reference rank/level prices and several multiplier categories.
- **Open:** actual number and names of slots, unlock conditions, whether bonuses stack, stat generation weights, upgrade odds and price formula, as well as the relationship between set faction and eligibility. Stub getters returning zero do not answer any of these.
- **Implementation direction:** use typed slots and explicit compatible-item checks, derive applied set bonuses from currently equipped pieces, and recalculate stats consistently when equipment changes. Confirm upgrades and warn before costly or irreversible actions.

### 10.7 Campaign, rewards and modes

- **Project target:** campaign, dungeons, arena, tower and guild activities in section 7. The chapter/stage totals and reward sources are planning targets, not established by this code pass.
- **Source observation:** campaign configuration separates chapters, difficulty-associated stage collections, map positions and loot-stage data. A stage declares a card composition, a random-position option, an exponent and fields named for two- and three-star thresholds. Stage-card data includes level, count, rank, ascension, combat-stat modifiers and leader flag. Loot uses entries, groups, packages and generation weights; one package type has CSV annotations.
- **Open:** unlock dependencies, actual enemy placements, the meaning of star thresholds, whether loot rolls are independent or exclusive, drop rates, pity systems, reward guarantees, and which operations are local or server-authoritative. Do not derive a star formula from a field name.
- **Implementation direction:** use project-owned stage definitions and a single validated reward transaction per completed battle; make replay and first-clear conditions explicit. Player-facing reward previews must distinguish guaranteed and chance-based rewards.

### 10.8 Technical and verification requirements

- Gameplay and simulation remain **GDScript**, with C/C++ reserved for visual effects and performance-sensitive work where useful. Target **Godot 4.7**, PC first at 1920 × 1080, then a separately designed phone layout.
- Do not use hero or unit portraits until requested. Use original art, identity and names; the reference informs the design but its artwork and branding are not to be copied.
- Build state machines, seeded randomness and automated tests for placement, legal targeting, action resolution, deaths, progression, equipment and rewards. Tests should state whether they validate a Deck of Doom decision or an independently verified reference behavior.
- The present game and its existing tests must not be assumed to implement every planned mechanic above. Earlier Godot 4.2 headless runs are not Godot 4.7 or graphical validation.
- Code-source study is ongoing; image, audio and model review proceeds in parallel at the user's request. The research index tracks review scope, not full behavioral understanding.

## 11. Expanded progression and mode notes from interface study

These are **reference-interface observations**, not newly finalized Deck of Doom rules. Exact behavior requires further source, data and runtime verification. Detailed declarations and paths: `reference-research/BROAD_CONFIG_AND_FEATURE_MAP.md`.

### 11.1 Preparing and confirming card upgrades

- Reference interfaces separate level-up preview queries (eligible sacrifices, XP gained, price and resulting progress) from the asynchronous upgrade request. Evolution similarly exposes readiness, sacrifice count and price before the evolve action. Ascension exposes price checks and a soul-mixing operation; ability upgrades expose per-slot availability and a cost query.
- **What remains unknown:** valid sacrifice classes, exact XP and rounding, level-cap overflow, resource sufficiency rules, whether favorite/equipped cards are protected, how a failed or interrupted request is reconciled, and the precise server/local authority boundary.
- **Deck of Doom design direction:** show a reversible preview with selected materials, cost and projected result; require confirmation before destructive actions; revalidate all conditions at commit time and preserve state on failure. The UI should report a clear reason when a material or card is unavailable. These are our design requirements, not claims that the reference behaves this way.

### 11.2 Collection, decks and equipment management

- Reference collection interfaces distinguish unit and hero pool capacities, card identity, deck membership and favorite state. Deck interfaces expose mode-specific decks, a leader, capacity, deck copies and batched card changes. Equipment-related config exposes set/slot/price concepts. Their exact capacity values and restrictions are not established.
- **Deck of Doom design direction:** prevent accidental use of the same item in incompatible slots; make deck membership visible before sacrificing a card; preview the results of equipment and deck edits; keep each saved deck's identity distinct from its displayed name. Define explicit protections and whether cross-mode reuse is allowed before implementing them.
- **Open:** whether equipping a card in multiple decks is allowed, how locked/favorite cards interact with sacrifice, whether auto-equip can be undone and under what conditions, and how full collection capacity affects rewards. Additional interfaces exist, but their runtime implementations still need review.

### 11.3 Campaign stars and possible rewards

- The reference `IFeatureCampaign` declares `StarsByCards(aliveCards, stageData)` and a separate `CountAliveCards(cards)` query. Together with the two named stage threshold fields, this supports investigating a survivor-based campaign rating. It does **not** tell us which cards count, the actual comparison operators, thresholds, or the complete formula. Sampled lower-level output has unsupported instructions and does not settle these points.
- `IFeaturePossibleLoot` exposes campaign and dungeon possible-loot queries, including distinctions named limited/unlimited. A possible-loot display is not a guaranteed reward, and the meaning of each limit remains open.
- **Deck of Doom design direction:** define stage objectives and rating rules before a fight; distinguish possible rewards from guaranteed rewards; ensure completing or replaying a stage cannot claim the same one-time reward twice. Star thresholds and reward tables remain project decisions until verified.

### 11.4 Dungeon, tower and arena boundaries

- Dungeon interfaces expose chapters, faction-related content and deck selection; tower interfaces expose floors, checkpoints, enemy-kill progress and reward queries; arena interfaces expose opponents, ratings, defense logs and league reward claims. These are capabilities suggested by signatures, not verified mechanics.
- Tower checkpoint configuration contains fields named for floor ranges, caged units, monolith effects and reward lists. Arena configuration includes matchmaking/rating settings and fake-deck parameters. Actual frequencies, scoring, rewards, matchmaking and whether an opponent is a live player remain unknown.
- **Deck of Doom design direction:** treat each mode as a separate ruleset layered on shared combat; keep mode-specific progress, eligibility, costs and reward claims explicit. Online and social features require their own architecture and are not implied to exist in the current PC build.

### 11.5 Configuration provenance and trust

- Reference code declares local JSON parsing/reference replacement, a configuration aggregation module and an addressable-bundle loader/cache interface. This does not establish which values are local, remote, missing or authoritative.
- **Deck of Doom design direction:** store original versioned configuration data separately from saved player state, validate it at load time, and record the version used by a save or battle. Never execute a downloaded script or treat an incomplete decompiler stub as an authoritative game rule.

### 11.6 Card experience after battles

- **Source observation:** `DataFeatureCardLevelUp` declares separate campaign, dungeon and general after-battle card-XP progress queries. Their parameters include battle outcome, card IDs and timing/configuration data. This is evidence that the code models such calculations; it does not show which cards earn XP, whether a loss grants XP, how boosts work, or any numerical formula.
- **Project direction:** if Deck of Doom adopts battle-earned card XP, specify eligible participants, win/loss behavior, caps and the exact reward breakdown; show the resulting card progression before committing rewards. Do not silently treat the declaration as a completed or reference-verified rule.

## 12. Battle results, saved state and transactions

These additions separate source-visible data contracts from the design of our own game. They do not assert that the reference client performs equivalent validation or that the current Deck of Doom code already implements these requirements. Further evidence is in `reference-research/REQUESTS_AND_STATE_REVIEW.md`.

### 12.1 Battle completion and reward application

- **Source observation:** the campaign completion request declares chapter, level, difficulty, win status, stars, a dead-card flag, autoplay information, effect records and defeated-enemy records. Its result declares card-level progress and reward items. Dungeon and tower completion requests have related but mode-specific fields.
- **Source observation:** the campaign completion handler declares named operations for a win, post-battle card XP and mission triggering, but its exported C# bodies are stubs. Lower-level output contains many unsupported instructions, so these names do not establish execution order or the actual reward calculation.
- **Deck of Doom design requirement:** represent a battle outcome separately from the reward preview and committed account state. On a valid completion, apply stage progress, card progression and rewards as one recoverable operation. A repeated completion request must not accidentally duplicate one-time rewards. Define the behavior for a loss, a retry, an interrupted save and a replay before shipping.
- **Open reference questions:** source of truth for stars, client/server validation, exact XP eligibility, the order of mission updates and reward rolls, and failure/retry behavior.

### 12.2 Upgrades, sacrifice and equipment changes

- **Source observation:** level and ability-upgrade requests contain a target card, sacrifice-card IDs and resource counts; an evolution request contains a target and resource/rarity/amount tuples; ascension identifies a target card. Equipment changes contain card and equipment IDs, equip/unequip lists and flags. This reveals input shapes, not legal materials, exact costs or processing order.
- **Deck of Doom design requirement:** check ownership, current card/item state, eligibility, selected quantities and sufficient resources immediately before an upgrade or transfer. Apply each operation consistently and make failures leave the player's prior state intact. Distinguish item identity from its definition, and present an explicit confirmation for destructive sacrifices.
- **Open reference questions:** whether equipped, locked or favorite cards can be consumed; resource substitution rules; maximum amounts; exact safety checks; and whether a batch operation is all-or-nothing.

### 12.3 Player state and provenance

- **Source observation:** a campaign progress model declares status, starts, wins and stars; an equipment model declares unique identity, set, slot, rarity, rank, level and attributes; a resource root model declares a resource-type dictionary. Serialization annotations describe the reference export and are not a design requirement for our save format.
- **Deck of Doom design requirement:** persist a versioned, validated player save containing owned cards and equipment, assignments, resources, decks and mode progress. Save enough information to resume safely and migrate future schema changes. Keep code-owned configuration separate from mutable player state and define handling for invalid or missing data.
- **Open reference questions:** exact persistence layout, autosave timing, conflict resolution, remote synchronization, offline guarantees, and the details of historical save migrations.

## 13. Visual interface, motion, VFX and asset direction

The latest user direction is to study the reference's UI, motion, visual assets and models **alongside** the ongoing code review. These notes combine our intended design with explicitly labeled evidence; they do not claim that the reference game has been run or fully reconstructed. Detailed evidence, asset metadata and GLB node paths: `reference-research/VISUAL_INTERFACE_AND_ASSET_REVIEW.md`, `reference-research/reference-asset-metadata.tsv`, and `reference-research/SELECTED_UI_GLB_HIERARCHIES.md`.

### 13.1 Art direction and platform

- **Deck of Doom requirement:** dark-fantasy atmosphere, readable layered UI, original artwork and identity. Build for 1920 × 1080 PC first, with a separately designed phone layout afterward. Retain the two existing 720 × 1280 environmental backgrounds as separate files, not a merged panorama.
- **Deck of Doom requirement:** during the current improvement pass, do not display hero or unit portraits; use intentional empty portrait areas and original environment/UI elements. Individual interface components should remain reusable rather than baked into a single whole-screen image.
- **Reference evidence:** the provided project images are generated visual concepts, not verified Black Deck screenshots. Their hierarchy, framing and visual density can guide our UI design, but their depicted numbers and gameplay should not be treated as evidence.
- **Current source reconciliation:** the PC desktop uses a five-item bottom-navigation bar and draws original hero/unit portraits. The former left-rail mismatch is resolved; the no-portrait requirement above remains unmet by the current source. This battle-presentation pass does not change that separate art-policy mismatch, and no graphical approval is claimed.

### 13.2 Hub layout and navigation

- **Source observation:** the exported main-menu hierarchy has separate background layers and nodes named clouds, birds, smoke, fire, ship, water, vignette, light and snow, plus grouped world actions, top resource regions, bottom UI and safe-area nodes. Those names do not establish exact rendered positions or runtime motion.
- **Our direction:** keep the living environment visible; group battle destinations and town services clearly; put Shop, Deck and other primary navigation on the **bottom**, never as the primary left rail. Keep frequently relevant resources visible at the top, with secondary resources shown contextually rather than crowding the bar.
- Each control should have distinct normal, hover, keyboard focus, pressed, selected, disabled/locked and notification states where applicable. A lock must explain how to unlock the feature. Use text or shape cues as well as color.
- Support mouse and keyboard on PC, then build adequate touch targets for phone. Respect safe margins, tooltips, modal focus and a clear back action. Do not claim the source node hierarchy proves exact PC or phone coordinates.

### 13.3 Living environment and accessibility

- **Source observation:** hub animation declarations reference bird objects, logo/load transitions, cloud speed/delay/scale ranges, tween lists and cleanup. Their exported method bodies do not establish timing, trajectories, opacity or actual runtime behavior.
- **Our direction:** combine a stationary painted environment with independently controlled fog/cloud layers, occasional embers, soft localized light and selective environmental movement. Avoid a uniformly pulsing screen or perpetual high-frequency flashing. Ambient effects should not obstruct text or hit targets.
- Provide reduced-motion and effects-volume controls. Reduced motion should stop decorative drifting, shaking and parallax, while preserving essential action feedback through text, color and/or immediate changes. Pause, transitions and leaving a scene must clean up active tweens and temporary effects.

### 13.4 Battle screen presentation

- **Source observation:** the normal battle GLB has named ally/enemy position groups, a leader-labelled slot in each group, deck counters, a text bar, leave/autoplay/speed controls, separate card/effect/projectile layers and damage-effect nodes. Its card GLB has Strength text, pattern/ability icons, shield/status elements, rarity groups and status labels. These are presentation placeholders, not verified board rules, positions or slot caps.
- **Our direction:** use clear opposing regions, a prominent active-turn indicator, readable Strength and status markers, unambiguous selected/valid targets and a concise battle event log. Keep core interactions unobscured by decorative art, popups, projectiles or floating numbers.
- Separate render layers for environment, target indicators, cards with intentional empty portrait placeholders, back/front combat effects, floating results, persistent controls and modal dialogs. A layer name from the export does not prove exact rendering order in the original game.
- The current battle logic has **one active front unit per side**, which is not the same as a fully modeled multi-position battlefield. Determine rules and tests before treating reference position nodes as implemented gameplay.

### 13.5 Action timing, VFX and feedback

- **Source observation:** UI declarations expose movement, melee/ranged attacks, projectile arrows, hit/full callbacks, damage bubbles, shields, status effects, deflection, shakes and per-card visual order. The C# bodies are stubs; exact animation speed, ease, effects and choreography remain unknown.
- **Our direction:** simulation emits a structured action/outcome; the presentation chooses a matching readable effect. Required families include melee impact, ranged projectile, damage/critical/block indicators, healing, shield changes and distinct application/removal cues for fire, frost, poison and lightning. Preserve text-based alternatives and avoid using color alone.
- Establish budgets for simultaneous particles, screen-space clutter and transient numbers. Temporary objects must expire or be recycled; don't let animation cancellation lose a simulation event. Autoplay and speed modes must remain readable and reduce or skip decoration rather than changing combat results.
- The resource inventory found 54 audio files by name and format, but none were auditioned in this pass. Original sound design should eventually cover navigation, card actions, hits, statuses, rewards and music; do not reuse reference audio without appropriate rights.

### 13.6 Deck, map, equipment and result interfaces

- **Source observation:** exported UI node hierarchies contain deck tabs and sorting/filtering, campaign/dungeon map groups, equipment slots and actions, and victory/defeat/reward groups. Node counts or names alone do not prove deck size, equipment unlock rules, map progression, reward conditions or visibility.
- **Our direction:** in deck building, keep the active lineup, card collection, sorting/filtering and power summary legible without obscuring each other. In equipment, distinguish empty, equipped, selected, locked and incompatible slots; preview changes and costs. In campaign, show a comprehensible path, stage state, difficulty, objectives and possible versus guaranteed rewards.
- The results screen should clearly communicate win/loss, progress, card XP where adopted, rewards, next action and a safe way back. Ensure reward display is derived from the actual committed transaction, not a separate guess.

### 13.7 3D models and technical asset provenance

- **Source observation:** the archive contains 659 GLBs; 41 contain at least one mesh and none has a GLB animation object in this particular export. Many other GLBs carry UI hierarchy nodes without embedded meshes. This does not mean that the original UI lacked sprites, particles, Unity animation controllers or runtime movement: those may be external or omitted by export.
- The asset metadata index identifies 1,002 image entries, 659 model entries, 54 audio entries and 27 font entries. The index is a technical inventory, not proof that all assets were visually studied, licensed for reuse or present in the live game.
- **Our direction:** create original assets and 3D props as needed; use mesh-based elements selectively where depth genuinely improves the presentation. Verify model scale, transparent sorting, materials, performance and accessibility in Godot 4.7 on the intended PC environment. Do not import reference character art, original UI assets or audio as our own.

## 14. Deep battle-board and feedback investigation

This section distinguishes **current Deck of Doom behavior**, **reference evidence**, and **open design choices**. It does not silently replace the planned mechanics in sections 1–7 or claim the reverse-engineered original is fully understood. Detailed sources, limitations and a proposed test matrix: `reference-research/BATTLE_BOARD_AND_FEEDBACK_DEEP_DIVE.md`.

### 14.1 What the reference board evidence does and does not show

- **Observed export:** the normal battle UI model has six named position children under each team's position group; one on each side is named `Pos_1_Leader`. The separate Gods UI model also has six named children per side but labels a different position `Pos_4_altar`. These are scene placeholders, not proof of active unit count, occupancy, formation, placement priority or leader-protection rules.
- **Important export limitation:** those position nodes have no explicit transforms in the inspected GLB JSON. Their exported default transform does not reveal the Unity UI anchors or screen coordinates. We cannot conclude that the original cards were stacked, arranged in a 2×3 grid, or positioned at any particular coordinates.
- **Cross-source observation:** battle UI fields contain arrays of `RectTransform` references; battle logic declares board-array containers and a `GenerateArray` method taking those UI position arrays. This supports a relationship between authored positions and battle placement, but the stubbed method and incomplete low-level output do not establish array dimensions or how indexes map to visual slots.
- **Our design direction:** keep gameplay slot IDs and occupancy independent from screen coordinates so the same simulation can support separate desktop and phone layouts. Choose the initial layout and slot graph only after stronger evidence or an explicit Deck of Doom design decision.

### 14.2 Zones and card identity

- **Source observation:** reference declarations distinguish deck, on-desk, cache, defeated-card queries, leader placement, summoning, control changes and mode-specific positioning. Their names do not prove the exact lifecycle, ordering or whether every zone is mutually exclusive.
- **Our design requirement:** assign each in-battle card a stable instance identity; define its owning team, current zone and optional slot explicitly. A card must not occupy two active slots or belong to two exclusive zones at once. Moving, dying, summoning, transforming and changing control must update state consistently.
- **Open decisions:** reserve order, vacancy-filling priority, full-board summon behavior, temporary cache meaning, removal/exile rules, whether summoned cards may enter a reserve, and whether transformed or resurrected cards retain identity. Do not collapse these cases into one discard list without specifying their differences.

### 14.3 Targeting and attack patterns

- **Source observation:** attack-pattern names include Default, Cross, LineVertical, LineHorizontal, Random and All. Separate declarations accept an attacker/target or a pattern/target/count; ability targeting also exposes target type, filter, tags, priority and count. Low-level output supports delegation from the explicit-pattern overload to a pattern-finding method, but that method contains many unsupported instructions.
- **Unknown:** exact pattern geometry, whether Cross includes its center, orientation, edge clipping, target caps, random distribution, duplicate hits, neighbor/mirror rules, priority tie-breaking and the order in which filters are applied. A visual name is not enough to decide any of these.
- **Our implementation requirement:** before adding true positional combat, define a documented board topology and a legal-action query. Use the same legality result for mouse, keyboard, AI and eventual touch input. Invalid actions must give feedback and must not silently consume a turn or random state unless that is an explicit rule.
- **Preview requirement:** show the selected actor, chosen target and potentially affected positions without rolling random outcomes during hover. Revalidate at commitment if the state has changed; never display a guaranteed hit when the rules only support a possible target.

### 14.4 Battle results versus visual playback

- **Source observation:** reference interfaces separately name logical move/effect delivery and visual melee/ranged animations, with callbacks named for hit and full completion. They do not establish the real order of damage, visuals, callbacks, pauses or cancellation.
- **Our design requirement:** compute and commit combat state through the rules system, then present the result as a sequence of identifiable events. Playing, skipping, canceling or accelerating visuals must not apply an action or reward twice. The view must reconcile with committed state if the player changes screens or uses reduced motion.
- **Required tests:** the same valid action and random seed must produce the same battle result with normal, fast and reduced-motion presentation. Test simultaneous deaths, interrupted VFX, repeated callbacks, stale targets, full boards, empty reserves and terminal-state ties under an explicitly written policy.

### 14.5 Current implementation and migration boundary

- **Current code:** `scripts/battle.gd` deploys six field cards and three reserves per side, with the hero in player field slot 3. The player selects a living friendly field card and then any occupied enemy field slot; the enemy responds automatically. Melee retaliation uses the defender's pre-hit Strength, ranged attacks do not retaliate, and a frozen defender cannot counter. Fallen cards are replaced from a random reserve; a side loses only when it has no living field cards or reserves. Hero-specific protection/defeat is not implemented. These are project behaviors, not verified reference facts.
- **Current UI:** `scripts/desktop.gd` uses click-to-target with no combat action buttons, a five-item bottom bar, and original hero/unit portraits. The portrait use conflicts with the no-portrait target in §13.1. Space targets the first occupied enemy card after selection; H opens battle history and F1 opens the field guide. Desktop heal/evade/summon support-event cues are documented in §41; source inspection does not verify their rendered appearance.
- **Maintaining the contract:** keep legal targeting, reserve fills and side-wipe checks in the simulation; presentation consumes committed events and must not mutate combat. Add regression coverage for rule changes, especially the unresolved hero-protection decision; do not present these project rules as recovered Black Deck behavior.
- **Historical validation note:** this earlier study recorded a Godot 4.2 feature string and headless 4.2 tests at the time. The active `project.godot` now declares Godot 4.7 with GL Compatibility; rendererless smoke results are not graphical acceptance, and no current in-engine rendering review is recorded in this section.

### 14.6 What card tap/press evidence adds

- **Reference evidence:** `BattleCardUI` declares `OnTap` and `OnPress`; the battle-card feature declares corresponding interaction methods, card/UI lookups, a last-tapped-card field, card information, move-check and team-active helpers. Selected lower-level blocks contain named card lookup calls, but also many unsupported instructions.
- **Still unknown:** whether tap attacks, selects, opens information or behaves differently by state/mode; whether press has a distinct gesture; and exactly when cards are highlighted. Do not imitate an inferred interaction as if it were verified.
- **Deck of Doom requirement:** whichever interaction is chosen, separate inspection from destructive action, show valid targets and provide equivalent keyboard operation. Validate the selected action through the battle model, not just a glowing UI element.

## 15. Detailed card progression, abilities and equipment

The independent, expanded rules for these systems are linked at the top of this document. This section summarizes the latest cross-source findings and preserves the distinction between **reference evidence**, **project targets** and **open decisions**. None of the unverified numerical rules below should be silently treated as a fact about Black Deck.

### 15.1 Card identity and progression axes

- **Source observation:** card definitions, saved card instances and battle-facing card interfaces are distinct. The saved card interface exposes separate instance ID, config ID, rank, level, XP, ascension, ability levels, equipped items and foil level.
- **Our design requirement:** represent a card's immutable definition separately from each owned copy and each temporary battle instance. Two copies of the same definition need independent IDs, levels, equipment and upgrade history. A battle outcome must not erase the persistent card unless an explicit game rule requests it.
- **Source observation:** this snapshot defines separate rarity and rank enums. The max-level query accepts rank, rarity and a cap configuration; it does not prove the existing project proposal of `10 × stars`, starting-star values or the exact maximum level. Keep those as project targets pending evidence or a final balance decision.
- **Open:** whether rarity can change, exact rank/star mapping, cap modifiers, overflow XP and whether equipped/favorite/deck-assigned copies can be sacrificed.

### 15.2 Leveling, evolution, ascension and foil

- **Leveling:** interfaces separate sacrifice/XP/price/progress queries from a level-up action; the request contains target, selected card IDs and resource counts. The data layer also declares battle-XP calculations. Exact XP curves, eligibility, battle recipients and costs are unknown.
- **Evolution:** interfaces expose readiness, sacrifice count, eligible materials and prices, but the sampled handler and data-layer exports are incomplete. The proposed same-rank materials and level reset remain project rules to validate or finalize, not recovered behavior.
- **Ascension:** data declares a Strength multiplier and several other stat modifiers, plus resource-price/mixing interfaces. Frequency, rarity eligibility, cost and exact formula remain unknown.
- **Foil:** configuration exposes foil level, `Power`, critical-chance/damage fields and rarity-dependent price queries. It does not prove a particular Strength boost, eligibility or glow effect. Decide separately what is cosmetic and what changes gameplay.
- **Transaction requirement for our game:** preview the exact result and cost; confirm destructive actions; revalidate ownership/materials/currency; apply a single recoverable change; prevent duplicate spending on repeated input. Define the result of overflow XP, save failure and interruption. These are requirements, not claims that the current implementation already meets them.

### 15.3 Ability slots and effect lifecycle

- **Source observation:** definitions expose attack, two passive and leader ability lists; the ability-slot enum also names Hero, Foil and Trait. Level/ascension bundles and per-slot ability-level queries exist. They do not prove that all slots are active on every card or specify unlock rules.
- **Our design requirement:** separate ability definition, owned slot/level, per-battle trigger counters and individual effect instances. Specify target rules, trigger conditions, chance, duration, stacking, expiration, source/target ownership and suppression for each ability. Protect deterministic resolution from runaway trigger chains.
- **Open:** exact filter order, chance/accuracy interaction, value snapshots and how status effects persist through death, transformation or control changes. Existing fire/frost/poison/lightning descriptions remain our planned rules, not confirmed source behavior.

### 15.4 Equipment, accessories and set bonuses

- **Source observation:** the current snapshot's equipment-slot enum names Sword, Helmet, Shield, Gloves, Chest, Foot, Ring, Necklace, Banner and Foil, in addition to sentinel values. This proves enum names only—not which are equippable, current slot counts or unlock thresholds.
- **Source observation:** the pinned equipment-rarity enum ends at Legendary and does not contain Mythical. The earlier note about Mythical in recent updates is unverified for this snapshot; do not build it as a confirmed reference rarity.
- Equipment data declares unique item IDs, slots, rarity/rank/level, set IDs and attributes; configuration includes slot locks, set counts/effects, stat generation and upgrade queries. Actual values, percentage formulas, set stacking, accessory unlocks, upgrade caps, prices and probabilities are unresolved. A method named `GetChanceKey` alone does not prove that upgrades can fail.
- **Our requirements:** typed compatible slots; independently identified owned items; no duplication/loss on swap, unequip or card sacrifice; a shared stat calculator for preview and combat; clear set progress and upgrade/cost confirmation. Do not copy names or visual assets from the reference as our game's identity.

### 15.5 Current implementation boundary and verification

- `scripts/game_state.gd` keeps static unit definitions and an owned collection; duplicate pulls do not create independent card instances. It now persists per-owned-unit `card_ranks` (rank 1–5, +1 Strength per rank above one; next-rank cost is 100 × current rank) and `card_skill_levels` (0–3; costs 200/400/600). These are keyed by unit definition ID and are distinct from rarity, campaign survivor stars and Sparring Pit levels.
- Innate skill upgrades change only the owning unit: each level adds one fire/poison damage per turn-start tick, one frost-freeze turn, one lightning-silence turn, or one regeneration Strength. Unowned units and units without an innate skill cannot be upgraded. Equipment, rank, training and faction bonuses still feed the common `modified_card()` Strength calculation.
- Save version 7 validates these dictionaries on load. Rank and skill purchases use the shared snapshot/rollback save transaction; old saves default to rank 1 and skill level 0. The feature does **not** provide independent duplicate instances, XP, evolution, ascension, foil or the full typed-slot/accessory systems described in this research section.
- `tests/progression_smoke.gd` covers rank/skill costs, Strength and combat effects, persistence and failed-save rollback. Godot 4.7 runtime and graphical verification are still outstanding; gdtoolkit parsing is static and does not establish balance or rendered behavior.

## 16. Ten connected card systems: deeper planning pass

Detailed observations, open choices and acceptance tests are in [Card acquisition, collection and mastery](rules/CARD_ACQUISITION_COLLECTION_AND_MASTERY.md); reference paths and limitations are in `reference-research/TEN_CARD_SYSTEMS_DEEP_DIVE.md`. These are design/research notes, not a claim that any of the ten systems is implemented or that its details match the original game.

1. **Summoning:** the reference interface declares possible-card pools, rarity-rate queries, prices and a guarantee-related query. No actual percentages, guarantee cycle, purchase rules or monetization requirements are recovered. If Deck of Doom uses random draws, disclose the actual configured pool and probabilities, preserve deterministic transaction results and never award twice on replay.
2. **Fragments:** reference declarations connect a card ID with shard counts, prices and limits. Exact costs and substitution rules are unknown. Our proposed deterministic redemption must identify the target, validate capacity and resources, and consume once only after confirmation.
3. **Collection capacity:** reference interfaces distinguish unit and hero counts/maxima. Actual capacities and full-inventory behavior are unknown. Our collection must preserve independent card-instance identity and define overflow rather than silently losing rewards.
4. **Decks and membership:** mode-specific deck, leader, membership and copy interfaces exist, but the exact reference composition and card-reuse restrictions are not established. Our deck-copy operation should copy assignments rather than duplicate owned cards, and stale or invalid assignments need clear feedback.
5. **Account-level cap:** the source declares current/next card cap and rarity-named cap-bonus fields. Their values and interaction with rank/rarity are unknown; do not treat the `10 × stars` project target as a verified complete reference formula.
6. **Traits:** support, sacrifices, resource prices and trait bonuses are modeled. Do not infer universal access or exact rarity eligibility from epic/legendary-named config lists. If adopted, trait changes require explicit costs, preview, protected-card policy and stat tests.
7. **Foil:** upgrade/reset/possible-upgrade and essence-return queries exist, but reset amounts and stat formulas are unknown. Separate cosmetic treatment from any gameplay bonus and respect reduced-motion settings.
8. **Fusion:** selected recipe slots can declare card ID, level, rank and ascension; timing and limit fields also exist. Those declarations do not establish actual recipes, consumption, schedules or refund behavior. If adopted, validate all ingredients together and do not consume the same card twice.
9. **Auto-equip:** execute and undo interfaces exist; the scoring objective and undo guarantees are unverified. Our design should preview item moves and set/stat changes and avoid claiming a heuristic is objectively optimal.
10. **Conversion and resources:** interfaces expose conversion amounts/prices and resource counts/caps. Exact rates, timers and authority remain unknown. Any project transaction must define stale previews, repeated input, failure and recovery before it is described as reliable.

**Priority:** first establish unique owned-card/item IDs, versioned saves, a single stat calculator and a recoverable transaction layer. Then add card and equipment progression using explicit data and tests. Summoning, fragments, traits, foil, fusion, auto-equip and conversion are subsequent design/implementation decisions—not features already guaranteed by this research.

## 17. Twenty critical research questions

The evidence-backed [twenty-question research report](reference-research/TWENTY_RESEARCH_QUESTIONS.md) covers board layout, input, turn order, damage, effects, progression, equipment, summons, campaign, dungeons, tower, arena, guild boss, rewards and battle presentation. It distinguishes reference declarations from observed mechanics and records what remains unknown. In particular, formation, target selection, combat formulas, mode schedules and actual reward probabilities remain unresolved; earlier project ideas must not be presented as verified reference rules.

## 18. Battle-flow translation research

The [C# battle-flow to GDScript report](reference-research/CSHARP_BATTLE_FLOW_TO_GDSCRIPT.md) separates observed C# interfaces, sampled decompiler stubs and original project design. It maps field/position structures, card identity, AI move candidates, effect delivery and animation callbacks; none establishes a complete execution order. Our proposed GDScript simulation uses validated commands, explicit battle state, mode-specific rules and ordered presentation events, but remains a design to implement and test—not a verified copy of the reference. Current single-front-card behavior and hard-coded elemental rules are project choices, not established reference mechanics.

## 19. Summoning and original characters

The [summoning and character research](reference-research/SUMMONING_AND_CHARACTER_RESEARCH.md) maps reference C# character definitions, owned instances, battle representations, faction/class/attack enums, normal and fragment summon interfaces, requests, result views and summon-related assets. Single/ten summon UI and weighted-pool fields exist, but actual character rosters, rates, prices, guarantees and complete transaction behavior were not recovered. Do not represent guessed values as reference facts.

For Deck of Doom, design original characters and factions as data, preserve distinct owned-card instance IDs, and plan configurable, transparent summon pools and a recoverable grant transaction. These are implementation goals, not existing features. Continue using empty frames and no hero/unit portraits during the current pass, as requested.

## 20. Character variety, stats and equipment evidence

The [portrait and combat-stat study](reference-research/CHARACTER_PORTRAITS_AND_COMBAT_STATS.md) visually reviews individual reference portraits and establishes a broad mix of humans, nonhuman humanoids, creatures, constructs and objects. Our roster must not be all-human; create original varied characters, while keeping hero/unit portraits out of the game during the current pass. Visual weapons and armor do not prove actual equipped inventory or abilities.

The C# model exposes current/max Strength, HP-related UI, attack types/patterns, damage flags, equipment attributes and set configuration. It does not yet establish exact per-character HP/attack values, the relationship between Strength and attack, equipment restrictions or numerical formulas. Keep such specifics explicitly provisional until supported by reliable code or data.

## 21. Ability, equipment and effects deep pass

The [abilities, equipment and VFX research](reference-research/ABILITIES_EQUIPMENT_AND_VFX_DEEP_DIVE.md) inventories the reference ability-type enum, common trigger/target/value schema, selected specialized configs, equipment generation and upgrade interfaces, battle FX architecture, and eight visually inspected effect textures. These are evidence of supported data shapes and visual resources, not verified individual character kits, exact formulas or observed animation. For Deck of Doom, use original event-driven GDScript rules and original layered effects with explicit ordering, accessibility and tests; keep character portraits as placeholders during this pass.

## 22. Character configuration and Deck of Doom application

[Part 1: character configuration and project plan](reference-research/CHARACTER_CONFIGURATION_AND_DECK_OF_DOOM_PLAN.md) traces the C# definition schema, config collections, ID lookup declarations, entity serializer leads and owned/deck/battle representations. A recursive search of 2,758 extracted JSON files found none of seven specific configuration keys; this is not proof the underlying data is unavailable. Real per-character stats and ability mappings remain unknown.

For our original GDScript game, the proposed architecture separates validated immutable definitions, unique owned instances, derived deck stats and transient battle state. A staged migration must preserve the existing version-3 save, selected cards, gear, coins, progress and settings, and must test failure/recovery before claiming safe transactions. Diverse original character concepts are planned, but no unit/hero portraits should appear during the current pass.

## 23. Ability execution and GDScript application

[Part 2: ability execution](reference-research/ABILITY_EXECUTION_AND_DECK_OF_DOOM_PLAN.md) separates ability configuration, per-card ability state, effect context, trigger/delivery APIs and presentation. Selected ISIL supports a narrow observation that `BattleCardEffect.TurnCompleted` advances its tracked turn only when the pause flag is clear; it does not establish when that method is called or when effects expire. Actual damage, targeting, trigger order and character ability assignments remain unresolved.

For Deck of Doom, plan explicit ability/effect instances, event contexts, validated actions, bounded deterministic trigger queues, defined duration/stacking rules and independently skippable visual playback. These are project design proposals; preserve and test the existing rules until a replacement is ready.

## 24. Equipment execution and Deck of Doom application

[Part 3: equipment execution](reference-research/EQUIPMENT_EXECUTION_AND_DECK_OF_DOOM_PLAN.md) maps equipment instances, slots, stat generation, sets, upgrades, request schemas and upgrade presentation. Selected ISIL supports narrow lookup observations, but incomplete handler instructions do not establish full formulas, chances or transaction semantics. A targeted search of extracted JSON did not locate the eight checked equipment-table keys; this does not rule out other representations.

Our proposed GDScript architecture separates item definitions and owned instances, uses one validated stat calculator and treats equip/upgrade/sell as recoverable operations. A future v3 save migration must preserve all three existing artifacts and assignments, including multiple legacy items per card; no item may be silently dropped when slot rules are introduced. This remains a design and test plan, not implemented functionality.

## 25. Summoning execution and Deck of Doom application

[Part 4: summoning execution](reference-research/SUMMON_EXECUTION_AND_DECK_OF_DOOM_PLAN.md) traces normal banner, fragment, gods-related and combat-summon declarations separately, including prices, index/weight, request/result, event and reveal structures. Selected ISIL contains unsupported operations and does not establish actual odds, guarantee thresholds or transaction order. Hypothetical numerical examples in the report are original illustrations, **not Black Deck or final project values**.

The proposed original GDScript system requires validated versioned pools, unique owned-card instances, transparent effective rates, explicit optional guarantees, and a tested recoverable debit/grant/receipt transaction before connecting one/ten reveal UI. Combat summons remain transient; hero/unit portraits remain placeholders during the current pass. None of this is claimed as already implemented.

## 26. Battle behavior and Deck of Doom application

[Part 5: battle mechanics](reference-research/BATTLE_MECHANICS_AND_DECK_OF_DOOM_PLAN.md) examines position arrays and exported model nodes, deck/field queries, turns, targeting, AI, death/results and animation evidence. The normal exported model has six named nodes per side, but it does not establish a 2×3 formation or active capacity. Selected ISIL reveals a narrow attack-pattern delegation; incomplete conditions prevent reconstructing targeting, turn or victory rules.

Our proposed GDScript battle separates stable identities, data-driven topology, legal actions, deterministic resolution and presentation. Turn order, formation, damage and mode endings remain project design choices until verified or explicitly adopted. Preserve current behavior behind tests while changing the engine. The old empty-frame/left-rail mismatch note is a historical checkpoint: the PC desktop now uses bottom navigation but still draws original portraits, contrary to the separate no-portrait target recorded in the roadmap.

## 27. Presentation, motion, VFX and sound

[Part 6: battle presentation](reference-research/BATTLE_PRESENTATION_VFX_MOTION_AUDIO_PLAN.md) records C# effect/animation hooks, six exported GLB hierarchies, static visual observations and limited audio-header inspection. The GLBs have no exported animation tracks/meshes/materials in this sample; this does not imply the original Unity game lacked them. Eleven inspected RIFF files have zero length fields; estimates made from patched in-memory headers are conditional and are not observed playback.

Our proposed GDScript presentation consumes committed combat events without changing gameplay, supports original layered FX/audio and accessible reduced-motion/flash options, and must be graphically tested on Godot 4.7. This paragraph's old left-rail task is superseded: the current PC path uses five-item bottom navigation but retains original hero/unit portraits, which still conflict with the no-portrait target in §13.1. The battle, transitions, routes and back behavior remain subject to Godot 4.7 source/runtime checks; no rendered approval is claimed. Current presentation facts are summarized in §§39–41.

## 28. Project battle action: guard (historical single-front implementation)

> **Historical, superseded:** this Attack/Guard action belongs to an earlier one-front battle model. The active six-field battle has no Guard action or G shortcut; keep this text as implementation history, not a live rule.

This was an **original, provisional Deck of Doom rule**, not a recovered Black Deck mechanic. In that earlier one-front-card battle, the player could choose **Attack** or **Guard**. Guard spends the player's action: status damage and passive processing happen normally, then—if that card survives and is not frozen—it guards for the immediately following enemy turn. The enemy's direct strike damage against that front card is halved, rounding up. Guard does not reduce damage-over-time ticks, cancel applied elemental effects, or reduce the defending card's melee retaliation. If the enemy cannot attack, the guard still expires at the end of that enemy turn. A frozen or defeated player card cannot establish guard. No action is accepted after the battle result.

That earlier desktop exposed Attack (Space) and Guard (G) in its one-active-card model. This added one choice but **did not complete** the planned positional, targeted multi-card battle system. Balance, descriptions and visual/audio feedback required real playtesting; no saved-game schema changed.

## 29. Project battle action: swap (historical single-front implementation)

> **Historical, superseded:** this reserve-swap action belongs to an earlier one-front battle model. The active six-field battle has no Swap action or S shortcut; keep this text as implementation history, not a live rule.

This was an **original, provisional Deck of Doom choice**, not a verified Black Deck rule. The earlier player could spend an action to exchange the current front unit with the next reserve. The withdrawing unit retains its current Strength and unexpired effects and becomes the next reserve; the newly deployed unit faces the enemy turn immediately. Before a swap, the active card processes its normal status ticks and passive; frost prevents the swap and consumes the turn, and a card defeated by its status is replaced instead. If there is no next reserve, a swap is rejected without advancing the turn. The hero could not swap when no reserve remained; that desktop used Swap (S). The action did not implement a multi-position battlefield or free target selection.

## 30. Save protection (current) and battle reserve preview (historical)

> **Historical preview:** the desktop once showed the next reserve's name and Strength before the retired Swap action. The active six-field battle has no Swap control or next-reserve preview. The save-protection facts below remain current.

The current local save is written to a same-directory temporary file, flushed and then renamed over the original. A failed write or replacement reports failure and preserves the previous target file; covered in-memory deck, per-card progression, equipment, upgrade, setting and reward actions are rolled back. Invalid JSON and unsupported future save versions block subsequent writes so the existing file is not automatically overwritten; the desktop warns the player. This is not a complete backup, recovery, concurrency or power-failure durability solution. Version-3 through version-6 data remain supported. Version-3/4 linear campaign clears map through the original stable stage-ID list; version-5/6 stable clears pass through and old numeric star indices map through the same legacy list. Pre-v6 saves show the first-run opening until completed or skipped.

### Save transactions and victory retries

Lineup edits (including order), equipment, upgrades, reduced-motion settings and victory progress roll back in memory if saving fails. A failed victory remains pending and may be retried without double payment; desktop asks before discarding it, while the experimental phone screen prevents leaving via back or Escape until it is saved. Pending rewards are held in memory only and are lost if the game exits before a successful save. Smoke tests inject a failed save replacement and exercise rollback, retry, duplicate claim prevention and navigation. The test harness now tracks failures rather than allowing a later success exit to hide them. This does not provide fsync, concurrent-writer safety, recovery of a corrupt save, or crash-proof pending rewards.

### Connected campaign map and field guide

The PC campaign presents one scrollable connected map of 100 nodes across the ten existing card categories. Its text-free scenic backgrounds are cropped from `assets/production/campaign/ashen-road-biome-atlas-clean.png`; the atlas contains two columns by five rows in biome order, while tinted bands, route connectors, numbered nodes, labels and progress remain dynamic GDScript. Every biome has a trailhead, north/south routes, six connected middle stages and a guardian. Either opening route unlocks Level 04; the remaining levels lead to the guardian, whose first clear opens the next biome. The unused opening fork remains optional. If a version-6-or-earlier save already cleared the old guardian, its next-biome unlock remains intact and newly inserted middle stages are available as optional roads. Battles, elites, travel events, treasure caches and rest stops share this topology. Selecting a node shows requirements and status; battle details include the full nine-card enemy roster, Strength/type, first-clear reward range, replay purse and survivor rating. Version-3/4 linear counts migrate through the original 40 stable stage IDs; version-5/6 stable clears and numeric star records map through that same legacy list. New stars are stored by stable ID. First-clear coins are `60 + 40 × biomeIndex + 12 × levelIndex + 10 × (stars − 1)`, where the first two indices are zero-based within the ten-by-ten map; replays pay 20. Event/cache/rest rewards and all campaign values are project balance choices, not transcriptions of reference-game rules. The Black Deck RE UI-structure study and adaptation notes are in [Campaign map](rules/CAMPAIGN_MAP.md).

On desktop the battle field guide (F1) documents the current targeting and status rules without advancing battle. The campaign-flow smoke test checks branching progression and node transactions; desktop smoke coverage checks map scrolling, selection and battle entry. These are not a human balance or rendered-interface review. The phone screen remains an experimental compact fallback: it shows one front card per side with an ATTACK button that selects the first living card on each side, rather than the desktop's six-field click-to-target flow. Phone rules and presentation parity are unverified.

## 30. Summoning and Market (historical coin-pull snapshot; superseded for the desktop UI)

> **Historical snapshot:** the coin-based pool, 100/900 prices, ten-pull guarantee and three-relic Market below describe an earlier build. The active desktop Summon path uses token-paid sigil banners and per-banner pity; the old `summon()` API remains in `game_state.gd` but is not called by the desktop. See the current-state note above and §41. Do not use this section's legacy prices/pool as the live-screen behavior.

The Ashen Rite and the Market were initially implemented as transactional systems in `scripts/game_state.gd`, designed from the research in `reference-research/SUMMON_EXECUTION_AND_DECK_OF_DOOM_PLAN.md` §25. All numbers below were **original Deck of Doom choices**, not recovered Black Deck values.

### Pool and rates

- Pool: the 10 starter units plus 6 summon-only originals (Clockwork Sentry, Thorn Beast, Tide Wraith, Cinder Imp, Grave Choir, Ash Colossus). New units start sealed.
- Roll rarity first with integer weights per 100 — common 55, uncommon 27, rare 12, epic 4, legendary 2 — then pick uniformly among pool units of that rarity.
- Prices: 100 coins single, 900 coins ten. Guarantee: a ten-pull whose ten results are all common/uncommon re-rolls the last result from the rare+ sub-pool (12/4/2). There is no hidden cross-pull pity counter, and the screen says so.
- Duplicates are not re-granted; they refund 25 coins. The receipt records `dupe: true` per result.

### Transaction guarantees

`summon(count)` validates count, funds, pool integrity and save availability, then rolls the batch, applies grants/refunds, appends one receipt (history capped at 12) and saves. Any save failure restores the full pre-operation snapshot (coins, collection, counters, history) and reports cancellation. The reveal UI receives only the committed receipt: skipping, closing, restarting or double-clicking can never re-roll, re-grant or double-spend. RNG is a seeded offline generator for reproducible tests, not a security mechanism.

### Market

Three relics are sold once each: Ember Idol (+2 strength, 180), Tide Charm (+8% base strength, 320), Grave Bell (+4 strength, 480). `purchase_artifact` validates price/ownership/funds, debits, grants and saves under the same snapshot/rollback rule. Starter relics (price 0) are never sold. Unowned relics cannot be equipped or upgraded.

### Save version 5

Version 5 adds `campaign_cleared`, a validated dictionary of stable campaign-node IDs. `completed` remains a derived count of unique clears. Version-3/4 saves without node IDs map their old sequential completion prefix to the original stable 40-stage ID sequence. Version 4's collection, relic, summon-count and history fields remain supported. Numeric stage-star keys are migrated through the same legacy ID list when the campaign expands. Future versions block writes as before, and campaign claims use the existing snapshot/rollback save transaction.

### Save version 6

Version 6 adds the boolean `opening_seen` flag. Version-3 through version-5 saves load it as `false`, so existing players see the opening once; completing or skipping the intro saves the flag through the normal atomic-replacement path. A failed save restores the in-memory flag, and the intro still exits for the current session with a warning so the world is not blocked; it can replay next launch. Version-5 stable campaign-node IDs and existing collection, relic, summon, settings and progression fields continue through the same loader. Versions newer than 6 remain write-blocked in version 6.

### Save version 7

Version 7 expands the campaign from 40 to 100 stable stages while retaining the original 40 IDs. Old numeric survivor-star keys are converted to those IDs before subsequent saves; old cleared guardian IDs retain their next-biome unlock, and new middle stages in those regions remain optional. The new `card_ranks` and `card_skill_levels` dictionaries are keyed by owned unit-definition ID (not unique duplicate instances). Older saves default owned units to rank 1 and skill level 0. Rank is capped at 5, adds +1 Strength for each rank above one, and its next-rank coin cost is 100 times current rank. Innate skill level is capped at 3; upgrade costs are 200, 400 and 600 coins. Each level adds one fire/poison damage per tick, one frost-freeze turn, one lightning-silence turn, or one regeneration Strength, depending on the card's innate skill. These are project rules, separate from rarity stars, campaign survivor ratings and Sparring Pit training. Rank and skill purchases share the save snapshot/rollback transaction. Versions newer than 7 remain write-blocked.

### Honest limits

No balance or drop-rate tuning has been human-tested. The reveal choreography, 3D gate framing, generated art and button surfaces have not been seen rendered. Fragment redemption, pity counters, ads and monetization are explicitly not implemented (plan §9 sequencing).

## 31. Battle Formation and Hero Arts (historical single-front/action-button snapshot; partially superseded)

> **Historical snapshot:** the one-front layout, Attack/Guard/Swap/Rally controls, reserve picker and player RALLY described below belong to an earlier battle implementation, not the active six-field card-to-card battle. Current layout/input and the unresolved hero-target rule are recorded in the current-code note above. The campaign-star and first-clear-reward passage later in this section remains a separate project rule and should be checked against the active save/reward code rather than discarded with the old controls.

This section originally documented a formation screen replacing two lone cards.

### Field layout

- **Hero chips** sit above the field: player at (860, 272, 170 × 40), enemy at (1055, 272, 170 × 40), showing hero name and Strength.
- Each side shows its **front unit** (280 × 420 card) plus up to two **reserve minis** (130 × 150, rarity-tinted borders, at 800/1160 × 327 and 492). Empty reserve slots read EMPTY. Selection order from the Deck screen decides reserve order.
- The battlefield band (305, 267, 1565 × 523) layers a generated ruined-causeway backdrop, a live 3D arena viewport, a moonlight shaft, and two lantern glows sampled from the native atmosphere (lights 7 and 8).
- Action buttons are four 100 × 74 keys: **ATTACK (Space)** (882, 647), **GUARD (G)** (988), **SWAP (S)** (1094), **RALLY (R)** (1200, with the generated banner icon). The former three hint lines are merged into one field-guide line at (660, 779).

### Swap picker

SWAP no longer forces the next reserve. With more than one reserve reachable it opens a picker overlay listing up to the three nearest reserves (offsets +1..+3, centered cards at 770/990/1210 × 300, 200 × 280). Choosing a card spends the action and the old front returns to that reserve's slot; CANCEL or Escape closes the picker without spending anything. With exactly one reserve the swap deploys immediately. Out-of-range and zero-offset swaps are rejected by `player_swap_with` without consuming a turn.

### Hero art: RALLY (player side only)

- RALLY adds **+3 Strength** to the current front unit and then enters a **cooldown of 4 player turns** (each committed player turn except the rally itself ticks the cooldown down by one; the button shows ART 4…ART 1 while cooling).
- It is a real action: it consumes the turn and the enemy still acts. Invalid requests (battle over, cooling down) change nothing.
- Key **R** or the RALLY button; the button carries the generated `icon-rally.png` banner. The log line is "%s raises the rally banner: +3 Strength."
- Enemy hero arts are **not implemented** yet. Costs, strength and cooldown are original provisional values.

### Presentation events (FX)

Every strike, retaliation, damage-over-time tick, status application and rally emits a seq-stamped event into `battle.fx_events` (capped at 12, rules never read them). The desktop stamps each event on first sight and renders:

- floating **damage numbers** (−N) in red-gold, **buff numbers** (+3) in green and **status words** (FIRE/POISON/FROST/LIGHTNING) in element colors, rising 54 px/s and fading over 1.3 s above the struck side (player 627, 520 / enemy 1467, 520);
- a **slash arc** (`fx-slash.png`, procedural alpha) rotated over the struck side for the first 0.4 s of a damage event.

Reduced-motion mode keeps the numbers static (fade only) and skips the slash rotation. The native impact burst on the attack button is unchanged.

### Stars and first-clear bonus

- After a victory the survivors are counted as `player_units.size() - player_index` and rated by `stars_for`: **≥ 6 → 3 stars, ≥ 3 → 2 stars, otherwise 1 star**.
- The **first clear** pays `60 + 40 × biomeIndex + 12 × levelIndex + 10 × (stars − 1)` coins (so 60/70/80 on the opening node); biome and level indices are zero-based within the 10×10 campaign. Replays always pay the flat 20.
- The best rating per stage is stored in the save (`stars`, string keys → 1..3), survives restart, can improve on replay but never decreases and never pays twice.
- The victory label shows "VICTORY · N/3 STARS · +N COINS"; campaign cards paint the three star icons over the intel art (dimmed when not earned). The phone claim path passes the same survivor count.

### 3D arena, light and effects

- A SubViewport (1565 × 523, transparent, UPDATE_ALWAYS) renders: the original `octagonal-pedestal-blockout.glb` normalized to 5 units and seated by measured AABB (cylinder fallback if the GLB fails), two emissive TorusMesh faction rings (teal 2.35 at −5.5, ember at +5.5, y 1.5) counter-drifting at 0.25 rad/s, two 7-unit obelisks at ±9, a 13-unit ground disc, a Camera3D at (0, 8.5, 15.5) pitched −28° with FOV 46, a cool directional key light and a warm omni fill.
- The arena assembly rotates only while the battle screen is open and reduced motion is off; the reduced-motion state holds it still.
- Light layer: moonlight shaft at alpha 0.20, lantern glows at alpha 0.16 × native lantern sample, gold band border, existing attack flash retained.

### Honest limits

None of this has been seen rendered (rendererless build): backdrop/keyed icon fit, 3D camera framing, ring rotation, picker layout, float timing and star readability are unverified. Balance (+3 / 4-turn cooldown / star thresholds / +20 bonus) is original and untested. Enemy hero arts, formation movement during battle (units do not reposition into lanes), per-element status icons on the minis and sound are not implemented. The phone battle screen still uses the old single-front layout apart from sharing the star-aware reward claim.

## 32. Summon Portal and Reveal Cinematic (implemented, provisional presentation)

The Ashen Rite screen now plays a full portal choreography around the unchanged transaction (commit and save still happen before any presentation begins).

### Portal composition (2D)

- On first entry, `_build_summon_portal_viewport()` creates a transparent 520 × 520 SubViewport with one `Node2D` root. A `ColorRect` using `summon_aperture.gdshader` re-samples only the selected integrated plate's source-space gateway crop. Its bounded layers include a low-energy aura, one `ApertureEmissiveBloom2D` Sprite2D, three textured orbit sprites and a pool of 24 textured motes. The bloom reuses `world/light-glow-alpha.png` with additive CanvasItem blending, tier tint, scale clamped to 2.0–2.9 and alpha to 0.06–0.16; it enhances the existing gateway, not a second gate, and is not HDR/post-process glow or a physical light. No separate doorway/chamber, portal `Node3D`, mesh, camera or 3D light is constructed; retired portal GLBs and the spatial shader are not runtime dependencies.
- Banner `featured` rarity remains authoritative for art/effect selection: Uncommon → Verdant, Rare → Azure, Epic → Violet, Legendary → Rainbow. Four approved integrated world-plate PNGs supply both the scene and their own built-in gateways; presentation code crops only the matching aperture and does not composite a separate doorway or chamber. It does not duplicate or modify rates, labels, guarantees, prices, pools or receipts.
- `DeckSummonPortalEffect` supplies bounded tier-specific orbit, glow and particle samples (10/14/18/24 native motes; six in reduced motion). GDScript applies those samples to Sprite2D layers and retains a static per-profile fallback if the native extension is unavailable. Reduced motion freezes the choreography and preserves a readable static composition.
- The portal and reveal origin share page center `(1050, 465)`. Other page viewports (Battle, Town Records, Arena and Market showcases) keep their existing independent 3D construction and update budgets.

### Phase choreography (state machine unchanged)

| Phase | Timing | Presentation |
|---|---|---|
| idle | — | progress 0, selected integrated plate and palette with its own gateway aperture, restrained bloom/orbit/motes and chamber dust (2D `fx-rune-mote`). |
| channel | 0.9 s (unchanged) | progress ramps 0→1 linearly from `summon_phase_t`; bounded native glow, additive aperture bloom, orbit and mote samples respond while the integrated plate remains grounded; "THE CIRCLE ANSWERS...". |
| reveal | flash 0.25 s + shock 0.55 s + staggered cards 0.12 s each | see below. |

The commit, skip, close, reduced-motion and button coordinates are untouched: the tests that drive `_process(0.5)` still see channel → reveal at the same ticks.

### Reveal cinematic

- **Shockwave**: at reveal start `summon_shock_t = 0`; for 0.55 s a generated `fx-shockwave.png` ring expands from the ritual center (260 → 1760 px) under a gold bloom, fading out. Skipped under reduced motion.
- **Card fly-ins**: each card index stamps `summon_arrivals[i] = 0.0` when it becomes shown; the card is drawn from the portal center `(1050, 465)` to its grid slot over 0.45 s with ease-out cubic, scale 0.35→1.0 and tilt 0.7→0 rad. The stamp ages in `_update_summon`; SKIP and reduced motion stamp 99.0 so those cards land instantly.
- **Rarity beams**: while an arrival is younger than 0.9 s, a generated `fx-beam.png` column stands over the card in its rarity color (taller, 300 px, for rare+; 210 px otherwise). Epic and legendary cards also emit a small rarity-colored shockwave for their first 0.7 s.
- Existing elements kept: full-screen gold flash (skipped under reduced motion), native impact burst at the portal, staged grid, SKIP/CLOSE buttons.

### Screen transitions

Navigation transitions keep the exact state machine (0.32 s, switch at midpoint, disabled under reduced motion) but now render as **two gold-edged veil panels sweeping in from both sides**, meeting at the center seam with a brief gold flash at full cover, then parting to reveal the destination. No test-visible behavior changed.

### Honest limits

The integrated-plate 2D Summon composition, local additive bloom, beam/fly-in timing, panel-sweep aesthetics and mote density remain provisional; construction/data smoke checks and 1600 × 900 SwiftShader captures do not establish target-renderer quality, 1920 × 1080 appearance, or low-end device performance. Explicit visual sign-off remains pending. The retired GLBs and spatial shader are not loaded by the current Summon path. The reveal grid itself is unchanged; cards do not flip, and there is no per-card sound. The phone interface does not play this choreography.

## 33. Results Procession and Town Hall (implemented)

### Victory / defeat results overlay (desktop)

- When a victory claim **succeeds** (or a previously failed claim is retried successfully), a full-screen results procession opens over the battle; when the save fails, the inline pending result stays so the retry flow is unchanged. Defeat opens the overlay immediately (no reward is involved).
- **Victory**: node banner ("NODE 0X CLEARED" + node name), then **three stars slam in sequence** at 0.15 s / 0.45 s / 0.75 s — ease-out-back scale from 0.4→1.0 with a generated `fx-star-rays` burst behind each **earned** star (unearned stars stay dim at 16% alpha), a **coin count-up** from 0 to the paid reward over 0.8 s, a star verdict line, eight **survivor pips** (fallen dark, survivors gold — matching `player_index`), and RETURN TO CAMPAIGN.
- **Defeat**: "THE ROAD CONTINUES" panel with node reference, flavor line and the same continue button.
- Interaction: the overlay swallows all keys (F1/H/ESC blocked) and intercepts clicks; only the continue button (940, 800, 300 × 56) acts — it returns to the campaign through normal navigation (no retreat confirmation, because the outcome is resolved and any reward is settled). Navigating away by any means closes it.
- Timing is presentation-only: `results_t` advances up to 2.5 s. Under reduced motion the overlay skips the reveal sequence and draws the fully settled chest, earned stars, and medal/relic; reward audio is latched once and only for a successful reward.

### Town Hall (world place, second page)

The TOWN HALL world marker previously showed a "not implemented" placeholder; it is now a real screen:

- **Backdrop**: generated great-hall interior (chandeliers, moonlit windows, hearth glow, empty center floor).
- **Records panel** (305, 300, 470 × 550): a live **3D medallion trophy** — original `records-medallion.glb` (extruded five-point star, inset, support ring, stem, plinth; authored with trimesh) rendered in a 430 × 250 SubViewport with warm key light and cool rim light, slowly rotating (static under reduced motion) — plus five stat rows read live from the save: stars earned (maximum is three per battle node), campaign nodes cleared, collection (/16), rites performed, relics recovered (/6). Helper: `_town_stats()`.
- **Four service cards** (2 × 2, 500 × 265): WAR TABLE → Campaign, FORGE → Artifacts, QUARTERMASTER → Market, THE ASHEN RITE → Summon. Hover lifts the border; clicking routes through normal navigation. `_town_services()` is the single source of truth for both drawing and hit-testing.

### Artifacts screen

The inventory now draws over a generated **vault backdrop** (niche wall with empty pedestals, teal shafts) instead of the plain page background.

### Honest limits

None of this has been seen rendered: medallion framing, slam timing feel, rays look, pip readability, service-card balance over the hall backdrop and vault fit are unverified. The phone hub still has no results overlay or town screen; it shows reward feedback on the existing battle panel. There is no lifetime coin-earned stat (only current coins). Reduced-motion result settlement is implemented but awaits a rendered review.

## 34. Arena Circuit and Market Showcase (implemented)

### The Ashen Circuit (arena world place)

The ARENA world marker previously showed a "not implemented" placeholder; it is now a full screen with three exhibition bouts:

- **Bouts** (`game_state.ARENA_BOUTS`, fixed values): SCAFFOLD SCRAPPY — 30-coin purse, +0 strength, rival "Scrapyard Lead" (12); IRON CIRCUIT — 60 coins, +2, "Iron Marshal" (16); CHAMPION'S ROUND — 100 coins, +4, "The Uncrowned" (20). Rarities scale common → uncommon → rare; fire joins at slot 3 from tier 2, frost at slot 6 from tier 3 (tier index 0/1/2).
- **`battle.start_arena(state, tier)`** mirrors `start()` (same reset block, eight-unit lines from base `[6,5,7,5,6,4,7,5]` + bout modifier, "Circuit Fighter N" names) but never reads STAGES and returns false for an unknown tier. It requires `deck_ready()`.
- **Entering a bout**: ENTER button per row (1600, row_y+55, 230 × 50) sets `stage_index = -1`, `battle_arena_tier = tier`, resets the reward ledger and transitions to battle. Campaign battles set `battle_arena_tier = -1` at start, so the flag can never leak between modes.
- **Paying out**: `_claim_battle_reward` takes the arena branch first when `battle_arena_tier >= 0` — it pays `ARENA_BOUTS[tier]["purse"]` through `game.award_coins(amount)` (transactional: coins are added, `save()` runs, and a failed save rolls the balance back and sets `battle_reward_pending` for the existing retry flow). Stage progress, stars and `mark_stage_won` are never touched: a won bout leaves `completed` and `stars` unchanged; a lost bout pays nothing (claim refuses non-victories).
- **Battle header** shows "THE ASHEN CIRCUIT / <bout>" with purse instead of a stage line; the inline victory label reads "VICTORY · +N COINS" (or "PURSE NOT SAVED"). No star rating is shown for bouts.
- **Results overlay (arena mode)**: "BOUT WON" + circuit line, a generated `fx-coins` burst behind the 0.8 s purse count-up, "The circuit pays in full. No stars are kept here." and RETURN TO ARENA; defeat shows "BOUT LOST" with the circuit line. Continue routes back to the arena screen; ESC from an arena battle also returns to the arena. The survivor pips are shared with the campaign layout.
- **Arena screen**: generated sand-ring backdrop with lantern warmth, the circuit totem panel (original `arena-totem.glb` in a 470 × 400 SubViewport — plinth, tiers, shaft, gold rings, four-spike crown and finial under warm key/rim/ember light, rotating except under reduced motion), and three bout rows (830, 300/480/660, 1035 × 160) with purse, rival and modifier details plus hover lift.

### Market showcase

- The Market page now draws over a generated `shop-front-source.png` backdrop (lantern hall) instead of the slate table; all hit rects are unchanged (cards 305+i·526, 330, 496 × 430; BUY at +73, 660, 350 × 56).
- Each for-sale relic card gets a **3D showcase**: a 240 × 240 SubViewport holding the shared `octagonal-pedestal-blockout.glb` plinth with a billboarded `RELIC_ICONS` quad above it, warm and cool OmniLights, slow spin with a small bob (both frozen under reduced motion), drawn into the existing 140 × 140 icon rect. A soft drop shadow (7 px grow, 50% black) grounds each card.
- **Purchase celebration** (`shop_fx_index` / `shop_fx_t`): a successful buy starts a 0.9 s effect on that card — an expanding `fx-shockwave` ring, three staggered rising `fx-coins` sprites and a gold card flash; the effect retires itself. The state resets on the next successful purchase; failures start nothing.

### Honest limits

None of this has been seen rendered: totem framing, showcase pedestal composition, coin/shockwave FX feel, backdrop fit and bout-row balance are unverified (rendererless build). Bout purses, modifiers and flavor text are original and untuned; there is no bout history, ranking or repeat reward — every entry pays the same purse. The phone hub has no arena screen. Reduced motion parks the totem spin and showcase spin/bob; shop purchase celebrations are not started and an active one is canceled when reduced motion is enabled. The separate victory-result star slam remains a documented gap in §33.


## 35. Interface design system and reference review (implemented)

### Why this pass exists

Real-renderer screenshots showed every screen reading as "one generated illustration with flat dark boxes floated on top", a broken summon gate (pale blob), a swapped market/arena backdrop, button surface artifacts and empty regions. The user directed a redesign modeled on the Black Deck reference — inspecting its code and assets for things never looked at — while the project ground rules (``reference-research/RESEARCH_LOG.md``) still forbid copying reference source, art, branding or exact UI assets.

### Reference inspection (read-only)

- The ``game-ref`` submodule (black_deck_re @ 16d344fa, 939 MB) was initialized for study only. Inventoried: ``images/`` (1,002 files — button state sets, ``Vignette.png``/``SquareVignette.png``, Unity nine-slice ``*.9.png`` panels), ``fonts/`` (Orbitron/Roboto/Fira/Noto — none reused), ``models/`` (659 GLBs), audio, source exports.
- Re-read ``reference-research/VISUAL_INTERFACE_AND_ASSET_REVIEW.md`` and friends: layered backdrops with named vignette/light layers, stateful button sets, rarity glow groups on cards, deliberate draw layering (backdrop → markers → cards → effects → overlays), and the explicit direction that portrait-era textures must not be displayed during this pass.
- The eight ``reference/*.jpeg`` concepts (user-provided) set the visual target: ink-navy surfaces, gold hairline frames, gold display titles with ornament rules, gold primary buttons, glowing bottom nav.

### Generated interface kit (all original, alpha-verified by pixel probe)

``assets/ui/kit/``: ``plate-9.png`` (ink-navy gradient, gold hairline, dark rim, rounded — nine-slice source), ``gilt-9.png`` (double gold frame for key panels), ``inset-9.png`` (recessed wells), ``chip-9.png`` (pills), ``vignette.png`` (1920×1080, corner alpha ~0.78 → center 0), ``header-rule.png`` (fading gold lines + diamond), ``card-face.png`` (navy weave), plus ``assets/production/fx/fx-glow-{gold,violet,teal}.png`` (radial pools, center alpha 1 → corner 0). The button set (``primary/secondary`` × base/hover/pressed, 480×120) was regenerated clean — navy+gold and gold-gradient faces with no diagonal shine — and the old artifacts are gone.

### Code system (hit rects unchanged; all test coordinates preserved)

- ``hub.gd`` gains ``_nine_slice(tex, rect, border, modulate)`` (true 9-slice, corners fixed at border size), ``_plate``, ``_screen_veil`` (vignette + atmosphere) and ``_draw_atmosphere`` (16 warm dust motes with per-seed drift and twinkle; skipped under reduced motion). ``_draw_box`` now renders any surface ≥ 96×44 as the textured plate and keeps flat fills for bars and chips.
- ``desktop.gd``: ``_draw_button`` nine-slices the generated surfaces at every size with contrast-correct labels (dark navy on gold, cream on navy); section headers draw the gold ornament rule; the active nav item gains a pulsing violet glow; campaign/inventory/shop cards get drop shadows plus gold light pools; portrait wells (deck grid, deck detail, summon reveal) sit on the woven card face under the placeholder cross; the results overlay is framed by a gilt plate; the artifacts screen gains a **Relic Ledger** gilt panel in the former empty right half (recovered/equipped/upgrades/purse rows — display only, no new hit targets).
- ``_screen_veil`` runs once per frame between page content and navigation, so vignette and motes sit under the chrome. Motion-full builds queue a redraw each frame for the ambient drift; reduced-motion builds do not.

### Backdrop swap fix

The committed ``arena-source.png``/``shop-front-source.png`` were cross-wired: the Market drew the sand-ring arena and the Arena drew the merchant hall. Swapped back and verified with objective statistics (arena: bright teal-warm mean, lower-strip 0.36; shop: dark warm mean, lower-strip 0.09) because in-session image display proved unreliable for content verification.

### Summon gate and background hygiene

- The earlier 3D arch experiment was retired. Current desktop Summon uses the integrated-plate aperture and local additive bloom described in §32; the old arch material/camera work and spatial shader are historical, not runtime initialization.
- The global page band no longer draws the portrait-era ``main-left.png`` concept (which carried foreign UI labels); it now uses our own ``wilds-panel.png`` at low tint. The phone hub still uses the old portraits (out of PC scope).

### Honest limits

The new surfaces, glows, motes, ledger layout and integrated-plate Summon aperture/bloom still need target-renderer review. Earlier alpha probes, pixel statistics and headless suites do not establish visual approval. The ledger assumes up to six relics; with four or five owned it narrows but stays inside the frame. Continuous ambient redraw cost on low-end GPUs is unmeasured. The phone hub was not touched. Reference files were studied only; nothing from ``game-ref`` is shipped.


## 36. Ambience: moving backgrounds, mist, embers and light (implemented)

The follow-up reference set (user-provided Gemini concepts) shows the target: scenes that *move* — drifting fog, torch flicker, rising sparks, swaying light. Implemented as a pure presentation layer on top of §35, all original code and assets, all hit rects unchanged, everything frozen under reduced motion (the ambience clock reads zero, so every effect parks in a fixed pose).

- **Breathing backdrop**: `_draw_page_backdrop` now pans the page painting ±10 × 6 px on a slow sine (drawn oversized so no edge ever shows) instead of a static stretch. Applies to Artifacts, Town, Arena, Summon and Market.
- **Drifting mist**: new `assets/production/fx/fx-mist-strip.png` (1024 × 256 soft fog band, corner alpha ~0.002, center ~0.46). `_draw_mist_bands` slides two layers across the plate at different speeds (16 and 27 px/s, phase-offset) — pages get it over the backdrop, the battle causeway gets it inside the field band with cards drawing above.
- **Swaying moonlight shaft**: the generated `light-shaft.png` now drifts ±24 px and pulses 0.09–0.14 alpha over the page center instead of sitting still.
- **Torch flicker**: two warm `light-glow` pools at the flanks breathe on multiplied sines (7.3 Hz × 3.1 Hz and 6.1 Hz × 2.7 Hz) — independent of the native atmosphere sampler, so headless builds flicker too.
- **Rising embers**: the global atmosphere pass lifts ten warm sparks from the lower edge with lateral wobble, per-spark flicker and a fade toward the top (alpha 0 → 0.5), on every screen including world and battle.
- **Time gate**: `_ambience_time()` returns 0 under reduced motion (or before `game` exists), which freezes pan, mist, sway and flicker at a composed static pose; the continuous `queue_redraw` also stops, so reduced-motion builds do not pay for ambience.

### Honest limits

Nothing has been seen rendered: pan speed, mist density, shaft placement over headers, flicker frequency and ember readability are tuned by numbers, not by eye. The battle field keeps its static backdrop band (the live 3D arena layer inside it would desync from a panning plate) and relies on its existing native lantern sampling plus the new mist/embers. Market showcase, arena totem and portal cinematic motion are unchanged from earlier passes.


## 37. Presentation FX layer: director, shaders, native motion (implemented)

The third reference round asked for effects, VFX, light and "moving things" — plus code volume across GDScript, shader and C/C++. This pass adds a full **presentation layer** whose only inputs are screen coordinates, elapsed time and the reduced-motion flag. No FX path can read or write combat state, rewards or saves; gameplay still decides everything, the view only reacts.

### Architecture

- **`scripts/fx_director.gd`** — a pooled `Node2D` child of the desktop (created in `_ready`). It owns: elemental/combat sprite bursts (14), coin flights (22), floating text (12), glow halos (8), card dissolves (4), a button-sheen sprite, a rarity-shimmer sprite and the screen-shake field. All coordinates are **root space**; callers inside the page transform add `PAGE_CENTER_OFFSET` themselves. Scene transitions call `clear_all()` so no page-space FX can leak into another screen.
- **Battle events → FX**: `battle.gd` events gained optional presentation metadata (`data`): strikes carry `ranged`/`element`, guard emits its own event, defeated units emit `fall` with their rarity. `_spawn_battle_event` maps events to visuals — ranged strikes fly an elemental projectile arc (neutral/fire/frost/poison/lightning each with its own shot and flight), melee lands its element burst on the struck card (the four-frame steel cleave strip for neutral melee), every strike throws a C++ ImpactBurst spark shower tinted by the attack element, damage-over-time bursts in its status colour, status applies an arrow-down tag, rally an arrow-up plus gold glow, guard a shield hex, falls dissolve the card frame through the noise shader. `_draw_battle_floaters` keeps the existing rising numbers and now skips its slash arc for projectiles/status ticks (they have their own cue). Every strike nudges the shake field.
- **Shake**: `DeckShakeField` (C++, below) or an exact GDScript mirror when the extension is absent. `fx.shake_offset()` is applied to the desktop root's `position` each frame and returns to zero when the field expires; reduced motion never triggers it.
- **Purse roll**: the header coin counter eases toward `game.coins` (`_coin_roll`, ~45+/s minimum, gap-scaled) instead of snapping; reduced motion snaps. Purchases and rewards fire coin flights along native arcs from the source rect to the header icon.

### Shaders (`shaders/`)

| File | Role |
|---|---|
| `card_dissolve.gdshader` | Noise-threshold alpha cut with a burning gold edge for defeated card frames (progress 0→1 over 0.55 s). |
| `button_sheen.gdshader` | Skewed highlight band sweeping a re-drawn button texture (hovered primary buttons only). |
| `frame_shimmer.gdshader` | Wrapped diagonal shimmer for hovered epic/legendary cards in the deck. |
| `glow_pulse.gdshader` | Breathing alpha for reward-chest halos and reveal glows (time frozen under reduced motion). |
| `portal_vortex.gdshader` | Retired spatial shader from the earlier 3D portal experiment; unused by the current 2D Summon path. |

The dissolve threshold texture `shaders/fx-dissolve-noise.png` is generated by `tools/native/fx_noise_gen.cpp` — a dependency-free C++17 PNG writer (stored-deflate encoder, FNV-seeded four-octave value noise with wrap blending). Output is byte-identical across runs (verified with `cmp`).

### Native C++ (`native/effects/`)

Two new pure cores plus Godot adapters, following the existing presentation-only contract:

- **`arc_motion.{hpp,cpp}`** — quadratic-bezier screen arc with lift, spin, scale pop and end-fade. Reduced motion freezes every sample to one mid-flight pose. Used for coin flights and projectile travel.
- **`shake_field.{hpp,cpp}`** — dual-frequency decaying shake envelope; reduced motion and expired fields report exact zero offsets.
- **`godot_fx_motion.{hpp,cpp}`** — `DeckArcMotion` / `DeckShakeField` `RefCounted` adapters bound into the existing `deck_effects` GDExtension (rebuilt `.so` committed). `fx_director` instantiates them via `ClassDB` and falls back to an identical GDScript implementation when unavailable, so gameplay never depends on the library.
- **Tests**: `test_motion_cores.cpp` compiles standalone (`-Wall -Wextra -Werror -pedantic`, `MOTION_CORES_OK`), and `tests/native_effect_smoke.gd` now asserts adapter registration, arc endpoints/lift/fade, the reduced frozen pose, shake activation/expiry and reduced-motion stillness.

### Screen content added this pass

- **Results**: victory opens a generated reward chest (`chest-closed/open.png`) at t=1.0 with a gold halo burst and a coin shower to the purse; arena bouts stamp in a bronze/silver/gold medal (`medal-*.png`, tier-mapped) with an expanding ring. Star slams and the count-up remain from §33.
- **Summon (earlier 3D version)**: the gate gained an emissive core-orb GLB (`summon-core.glb`, core sphere + two gold halo rings) floating at the vortex centre. That portal implementation was retired; the current 2D gate does not load this model. The reveal still fires a star burst, teal halo and shake at the ritual centre.
- **Arena viewport**: a generated `doom-chest.glb` prize chest rests beside the totem under its own warm light (3D, original geometry from `tools/gen_glb_models.py`).
- **Battle danger**: below 55% front strength the screen vignette closes in with a blood-warm tint (static; intensity follows strength only).
- **Deck**: hovering an owned epic/legendary card runs the shimmer shader over its frame.
- **Buttons**: primary presses use the generated pressed art; hovered primaries get the sheen sweep.

### New generated assets

Coins (`coin-64`, `coin-spin` 8-frame strip), three arena medals, closed/open chest pair, four 4-frame elemental burst strips (fire/frost/lightning/poison), the Motion Canvas neutral-melee cleave strip, hit spark, star burst, shield hex, buff arrows, four new glow pools (green/blue/steel/ember), the dissolve-noise PNG (C++) and two GLBs (Python tool). All2D assets are alpha-probed (corner ≈ 0, centre opaque) by `tools/gen_pass7_fx.py`, which reports `PASS7_FX_ASSETS_OK`.

### Honest limits

Nothing has been seen rendered: arc peaks, shake intensities (5–6 px), sheen speed, shimmer width, chest layout beside the results copy and the arena-chest framing are numeric guesses pending screenshots. Pools are fixed-size; a burst storm beyond pool size silently drops the excess. The `.so` ships for Linux x86-64 only (unchanged policy). Reduced motion freezes shader time and resolves flights instantly, but per-frame sprite counts under reduced motion are not audited. Phone hub untouched; hit rects unchanged; 12 suites green headless.

## 38. Battle attack choreography and status presentation (partly current; Guard bubble is historical)

> The melee/ranged/status presentation described here is still the PC visual path. The **Guarded bubble** subsection refers to the retired single-front Guard action and is not produced by the current six-field simulation; keep it as implementation history, not a live battle cue.

Pass 8 studies how `black_deck_re` *declares* its attack presentation (C# API names,
exported GLB hierarchies and enum vocabularies — bodies are stubs, so no timing was
recoverable) and ships an original implementation of that shape in Deck of Doom. The full
evidence log is `reference-research/BATTLE_ATTACK_AND_STATUS_VFX_STUDY.md`. Presentation
only: every visual consumes committed `fx_events`, nothing touches stats, RNG or turn
order, and reduced motion keeps all information while removing travel.

### Reference shape that was studied

- `IBattleWindowAnimation.BaseAttack/RangedAttack` split melee and ranged attacks with
  `onCompleteHit` + `onCompleteFull` callbacks; `EffectArrow(..., overhead)` flies typed
  projectiles; `AttackScale` pulses the attacker; `ScaleShakeAnimation` reacts the target;
  `ShakeUI` shakes the window.
- `IConfigFightAnimationData` names the choreography: separate forward/back speeds,
  scales and easings for the melee lunge (`_M`), ranged parameters (`_R`), and target
  shake duration/power/vibration-count plus UI-shake profiles.
- `ConfigEnums.ParticleArrowType` and `models/Arrows.glb` agree 1:1 on 18 projectiles —
  every core element ships **both a Ball and a Wave form** (fire/lightning balls,
  frost/poison waves among them).
- `CardParticleEffectsType` + `models/CardFX.glb` (59 children) give one impact effect
  per element (`Fire_Damage`, `Frost_Damage`, `Lightning_Damage`, `Poison_Damage`, …);
  `CardCanvasEffectsType` gives persistent overlays (`Target`, shields, glows, stealth).
- `BattleCardUIFX` shows how a status reads on the card: `SetStatusEffect(AbilityType)`,
  a `StatusEffectUpdate(location, speed = 0.5)` sweep, **`SetEffectTurns(int)`** for the
  remaining-turn count, `StatusEffectReset` and a `UIDissolve` death fade.
- `BattleCardUIDamageEffect` floats numbers with scale+alpha tweens anchored to the
  target; `BattleCardUIDamageEffectType` is `Normal/Critical/Reduced` and the exported
  `CardDamageEffectsUI.glb` has the matching three bubbles (a guarded hit reads
  differently from a normal one).

### What pass 8 ships

1. **Melee lunge.** A melee strike travels the attacker card 120 px toward the defender
   over a 0.45 s envelope (ease-out out, brief hold, ease-in return) and scales it to
   1.08; simultaneous retaliation keeps its impact FX but waits for a free lunge slot.
   The struck card reacts with a 0.35 s decaying shake; a gold target frame pulses on the
   defender; a white/element tint flashes the art for 0.3 s. Impact (spark, tint, shake,
   number, slash) is stamped 0.16 s after launch — the `onCompleteHit` moment — while the
   lunge runs its full recovery (`onCompleteFull`).
2. **Element-distinct projectiles.** Ranged strikes fly original 96 px sprites
   (`proj-default/fire/lightning/frost/poison.png`) with per-element flight profiles:
   fire lobes high (peak 130, 1.5 spins, 0.46 s), lightning is fast and low (0.24 s) and
   flashes an extra spark on arrival, frost rides a flat crystal crescent (0.40 s),
   poison drifts a bubble arc (0.52 s), default shot 0.42 s. Balls spin along the arc;
   waves stay flat. The number and slash land at arrival time (reduced motion lands them
   immediately and skips travel).
3. **Status on the card.** Attaching a status sweeps an element wash across the art
   (0.5 s, motion-gated) and draws an element-coloured wash + edge glow while the debuff
   lasts. When a status breaks, a `break` event plays the shatter burst and a 0.5 s
   dissolve-out wash with a fading `FIRE FADES`-style floater.
4. **Per-turn reduction feedback.** `_tick_effects` now emits `decay` events carrying the
   remaining turns after every decrement (fire/poison/frost/lightning) plus `break` when
   the duration ends; each `decay` pops the status icon (white flash, +10 px growth) and
   flashes the count gold — the `SetEffectTurns` countdown made visible. Frozen/silenced
   turns tick the same way.
5. **Guarded bubble.** Enemy strikes through Guard carry `meta.reduced` and float a teal
   `-N GUARDED` bubble (the `Reduced` damage-bubble flavour); floater numbers pop
   1.45→1.0 on appearance like the reference scale tween.
6. **Fresh-battle stamp reset.** `battle.fx_seq` restarts at 0 each battle; the desktop
   now detects the sequence regression and clears `fx_spawn`/impact/attch clocks so the
   first events of a new battle are not silently swallowed (latent pass-7 issue fixed).

### Bounds

`LUNGE_DURATION = 0.45`, hit delay `0.16`, tint `0.3`, shake `0.35`, wash sweep/out
`0.5`, icon tick `0.45`, target frame `0.45` — presentation constants, not rules.
Hit rects and button geometry are unchanged; heroes never lunge; reduced motion skips
lunge/shake/tint/pulse/sweep and keeps washes, counts and numbers as static state.
12 suites + `tests/pass8_battle_fx_probe.gd` cover events, stamps, decay/break and
gating headless. No reference art, names or audio ship; new sprites are generated by
`tools/gen_pass8_projectiles.py` (alpha-probed).

## 39. Deck builder interface, directional navigation and motion study (implemented)

Pass 9 studies two references — the `oil-ui` motion/UX corpus and Black Deck RE's deck
builder *declaration* (C# fields + exported GLB hierarchy) — and rebuilds the deck screen
and screen-to-screen motion around them. Evidence logs:
`reference-research/OIL_UI_DESIGN_STUDY.md` and
`reference-research/DECK_BUILDER_LAYOUT_STUDY.md`. Presentation only: no stats, RNG or
turn order changed; reduced motion keeps every control while removing travel.

### Reference shape that was studied

- **oil-ui motion rules:** three motions per screen (press feedback, state provenance,
  first-entry stagger 40–80 ms), **one moving slab** for the selected tab indicator,
  directional page travel (next enters from the right, previous from the left, exit ≈
  60–70 % of enter duration), card hover tilt ≤ ±3.5° with pointer-following sheen,
  ONE ambient motion per screen, reduced motion = everything lands instantly.
- **Black Deck RE `DeckPanel`** = `HeroCardRoot(HeroCard) + CardsRoot[Card × 8]`; the
  `DeckBuilderWindow` C# drives `CardType` + `AttackType` filters, per-card
  `FilterCardPopUp` actions, battle-order moves and a dual-capacity collection panel.
  GLB translations were absent, so the numeric layout is our own (study §4) built on
  that structure.

### What pass 9 ships

1. **Big hero portrait panel** (page `305,344,430,500`): generated 1536² navy-and-gold
   warden bust (`assets/production/deck/hero-portrait.png`, `generate_image`), stats
   column (name / melee / strength / rarity), a Rally ability plate (+3 Strength for
   four turns, cooldown 4) and a slow sheen sweep — the screen's single ambient motion.
   The hero detail panel reads "the hero always leads the lineup" and offers no roster
   controls.
2. **4 × 2 lineup grid** (origin `757,344`, cards `156×200`, gaps `16/14`): the eight
   selected units in battle order with `#n` badges, ‹/› reorder arrows per card and
   dashed empty slots. Grid card body = focus only; arrows = `move_unit(±1)`.
3. **Two filter rows under the grid** (study §4): a kind slab `[ALL|HEROES|UNITS]`
   (`deck_kind`, mirrors `CardType`) at `757,770` and attack chips
   `[ALL|MELEE|RANGED]` (`deck_filter`, mirrors `AttackType`) at `1099,770`. The hero
   is attack-filter-proof and always first in the "ALL" collection.
4. **Collection strip + capacity row**: label row at `y816` shows
   `LINEUP n/8 · SEALED n` with ‹/› pagination (`deck_page`, 6 cards per page); strip
   cards `106×136` from `757,848`. Strip tap toggles the lineup, sealed cards route to
   the Summon rite. Footer readiness + `VIEW CAMPAIGN` sit at `y994`.
5. **Directional wipe with a connected background**: `_transition_to` derives
   `transition_direction` from nav indices; content offsets ±80 px (old screen exits
   toward travel, new enters from the opposite edge), the veil is a single gold-edged
   edge sweep (cover accelerates, reveal decelerates), and `bg_pan`
   (`60·dir·sin(π·p)`) shifts the page backdrop ×0.7 and the world segment ×1.0 so the
   background travels with the swipe — the pass-9 answer to "connected when I swipe".
6. **Sliding bottom-nav slab**: the active state rides one eased slab
   (`nav_slab_x`, spring 350/26 or exponential fallback) across the six-item bottom bar;
   the selected icon pops ≤1.12, hover only tints non-active items. Hit rects are
   unchanged (`55+i*257,974,245,80`).
7. **First-entry stagger + hover polish**: hero leads, grid cards follow at 60 ms steps
   (`_deck_k`, ease-out over 300 ms, first deck entry only); grid/strip cards tilt
   toward the pointer (≤0.05 rad) with a pointer-following gloss band and lit edge.
   Reduced motion or a non-deck visit lands everything at once.
8. **Native spring core (C++)**: `native/effects/spring_motion.{hpp,cpp}` implements a
   semi-implicit Euler spring (1/240 s substeps, gap clamp 0.25 s, finite guard,
   reduced-motion snap); `DeckSpringMotion` binds `configure/set_target/step/value/
   is_settled` to GDScript, used by the nav slab and `bg_pan` when the GDExtension
   loads (lerp fallback otherwise). Standalone suite prints `MOTION_CORES_OK`.

### Bounds

Wipe duration stays `0.32 s` (midpoint switch contract in `tests/desktop_smoke.gd`
unchanged); tilt/gloss/stagger/slab are presentation-only and park under reduced motion.
Detail-panel geometry and buttons (`1490,258,380×592`) are unchanged. 12 suites cover
the new coordinates (grid arrows, both filter rows, hero-first pagination, sealed strip
route). No reference art or names ship; the hero portrait is an original generated asset.

## 40. First-run opening, living world and quick menu (implemented; render review pending)

- After the engine boot splash, a separate first-run sequence crossfades from the wilds to the settlement, carries two short story cards into the title seal, then offers **BEGIN YOUR JOURNEY**. The generated `assets/production/intro/ash-wind.png` and `road-sigil.png` are deterministic overlays produced by `python3 tools/gen_opening_cinematic.py`; the scene reuses the existing painted world plates and does not add a competing asset or inventory system.
- `SKIP INTRO` and Escape/Enter/Space can end the sequence; a click on the begin prompt also continues. The intro draws above the desktop and blocks normal navigation until its exit completes. Reduced-motion mode skips travel and animation and opens directly on a still begin card. Save version 7 persists `opening_seen` alongside campaign and per-card progression; a failed save rolls the flag back and warns, but does not trap the player in the opening.
- The desktop world adds authored GDScript cloud/ray drift, clipped wind ribbons, moving water glints, rising embers and per-window lantern pulses. An optional native atmosphere sample is blended in when present; the GDScript path remains active without the extension. Reduced motion freezes these layers and removes embers.
- The six primary bottom-navigation destinations remain. The former Motion control is now a three-line menu with routes to the existing Shop daily offer, the Field Codex, existing Artifacts, and reduced-motion settings; the separate audio-settings control remains on the bar. The Codex groups the static hero roster and live unit collection under the ten campaign biomes, filters by kind/discovery, and sends unowned units to the existing Summon rite.
- **Verification limit:** Godot is not installed in this workspace, so the intro, navigation, crop bounds, text layout, animation visibility and reduced-motion behavior have not been rendered or runtime-tested. `tests/desktop_smoke.gd` and save-integrity tests cover intended state/input paths and must still be run in Godot 4.7 before treating the graphics as approved.

## 41. Screen-wide action feedback and VFX coverage (implemented; render review pending)

This pass re-audits the desktop and phone hub against the local Black Deck RE visual review and battle/status study. The reference exports expose a useful *shape*—separate selection, action, reward and status cues—but many animation bodies are stubs, so no reference timings or live behavior are claimed. New work is original and presentation-only; battle, save, economy, and campaign transactions remain the sources of truth.

- **Reusable UI echo:** `scripts/fx_director.gd` adds a fixed pool of 12 additive `fx-ring.png` pings. Each ping expands once and expires; it is used for campaign nodes/frontier, deck filters/cards/order and card details, Codex filters/records, dungeon-wing and summon-banner choices, inventory card/page changes, shop/town tabs, committed relic/faction/sparring and purchase/reward actions, plus successful battle entry/card selection. The pool is separate from combat bursts and is cleared with other page FX.
- **World / route feedback:** hovered desktop and phone-hub place markers now receive an accent halo and paired orbit arcs. Campaign node selection and frontier jumps get a biome-tinted echo; a successful campaign/dungeon/arena battle entry stamps the new field after its transition clears older effects. Resolving a first-clear cache, rest, event or aid/toll action sends its coin cue toward the purse.
- **Collection / equipment:** deck additions and order changes echo at the resulting lineup slot, including the card-detail controls; removals confirm at their control. Artifact equip/unequip and upgrade actions only stamp after a committed save; upgrades pull a few coins from the header toward the selected relic. Switching the selected inventory card or relic page also receives a small echo.
- **Rewards / progression:** token purchases and daily/weekly/supply claims receive a context-colored ring, burst/glow, and concise amount cue. A committed summon labels the exact token debit (and any coin duplicate refund) beside the pull control while the existing portal/reveal remains the primary reward choreography. Sparring assignment/unlock/level-up actions receive a slot-local confirmation; the transition to a newly ready drill is detected once and announces itself without changing the persisted timer. Its ready message stays still under reduced motion.
- **Desktop battle support events (this pass):** the PC event consumer now also maps the existing `heal`, `evade` and `summon` events to slot-local labels and original green/steel/violet glows. Full motion adds bounded ring pings and small arrow/star accents; reduced motion retains the same text without rise/pop, travel, bursts, rings or light. The event's side, slot and amount determine placement/copy. This closes a presentation-parity gap with the phone hub; no rule, stat, RNG draw or action order was added.
- **Already-covered screens stay distinct:** desktop battle keeps its element-specific attack/status FX, summon retains its portal/reveal choreography, results retain chest/medal/reward FX, and the arena/town retain their 3D trophy motion. The phone hub already consumes sequence-stamped damage, status, decay, heal, evade, fall and summon events once, using bounded projectiles/bursts and local hit text; committed battle rewards get a separate purse/relic confirmation. Modal transitions clear transient hub effects. These cues react to existing state and do not change combat, route or reward rules.
- **Reduced motion:** the new expanding pings are not spawned and any live ping is cleared when reduced motion is enabled. Page-level reward/spend helpers skip travel, pop and glow; static selected borders, labels, notices, saved rewards and progress remain. The phone battle uses still hit/status text instead of travelling projectiles and gives a static reward label; desktop results jump directly to the fully revealed chest/medal pose. Reward audio remains success-only and is latched to one playback per result. Summon debit/refund labels are held in place without a pop or rise. The shop's custom rising-coin purchase flourish is not started in reduced-motion mode and is canceled if the setting is enabled mid-effect.
- **Verification:** `tests/desktop_smoke.gd` covers ping allocation/capacity/expiry, result reveal/audio latching and reduced-motion settlement, plus successful campaign/dungeon/arena entry and battle-card selection, and no entry ping for a locked campaign node/dungeon room or unready arena deck. `tests/hub_smoke.gd` covers modal echo cleanup/suppression, one-shot battle events, still reduced-motion hit text, and reward FX only after the save succeeds. `tests/summon_ui_smoke.gd` checks that only a committed pull shows its token debit, that market celebration follows successful purchase and not failure, and that the confirmation stays static and any active shop flourish is canceled under reduced motion. The new `tests/battle_presentation_smoke.gd` checks desktop heal/evade/summon text, slot anchors, one-shot consumption, reduced-motion fallback and unchanged field/RNG/history state. No transaction was executed in this presentation pass. Source review found a separate token-banner rollback gap: `_roll_banner_batch()` advances banner pity and the state RNG before `_commit_banner_batch()` takes its snapshot, so a failed save restores currency, ownership, summon count and receipt history but not the pre-roll pity/RNG state. The failed-save case in `tests/summon_transaction_smoke.gd` covers legacy `summon()`, not `summon_on_banner()`; this economy path is unchanged here. Godot is unavailable, so suites, rapid-input rendering, screenshots, pool behavior in-engine and final visual balance remain unverified; no gameplay rules or hit rectangles were changed.
