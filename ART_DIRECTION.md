# Art direction — portraits, families, rarity (pass-10 follow-up)

Read-only reference: `game-ref` (Black Deck RE @ `16d344f`, `.gdignore`d,
never committed). Portraits were opened and studied directly
(`Arthur`, `Golem_Default`, `Rat_king_Default`, `Archer_Default`,
`Archer_Poison`) plus `reference-research/CHARACTER_PORTRAITS_AND_COMBAT_STATS.md`.

## Black Deck style rules (what we borrowed, not their art)

1. **Frame-filling bust / three-quarter crop** — the character occupies ~90%
   of the card; props (bow, sword, crown) break the frame edge.
2. **Vivid saturated color on bright radial-glow backgrounds** — cyan, amber,
   green, violet glows behind the character; not dark moody vignettes.
3. **Clean stylized painterly rendering** — smooth blends, confident shapes,
   readable at small card sizes.
4. **Expressive faces / eyes** and one clear silhouette per character.
5. **Portrait orientation only** (user rule): every portrait is a tall
   vertical frame (target ~3:4, e.g. 896x1200; never landscape or
   square). Prompts open with "Vertical portrait orientation — tall 3:4
   portrait canvas"; verify PNG header width < height before committing.
6. **NO frame, NO border, NO white outline on the picture** (user rule) —
   the illustration fills the canvas edge to edge; frames belong to the
   game card (our navy+gold `CARD_FRAMES`), never to the portrait itself.
   Prompt negatives: "no frame, no border, no outline, no white edge
   stroke, no ornamental corners, no card back". Draw code adds no
   outline around portrait wells either.

## User rules (locked)

- **Rarity scales the spectacle:** the stronger the rarity, the cooler the
  look — common = clean simple silhouette; uncommon = element flair;
  rare+ = ornate, luminous, imposing (glow, sparks, ornament).
- **Families:** the same archetype ships as elemental themes (fire / frost /
  lightning / poison) — same composition and prop layout, palette and element
  effects swap; each theme carries its element's skill.
- **Non-human majority** — humans are the minority of the roster (constructs,
  undead, avians, reptiles, goblins, beasts, humanoids).
- **Generation batches:** max 10 images per turn; when the user types `c`,
  continue with the next batch. Review between batches.

## Categories & codex (user rule)

Black Deck organizes every card (heroes and units) into ten biome
categories. **REVISED (user, 2026-12-19):** use names **close to
Black Deck's own words** — plain English like TEMPLE, FOREST, ABYSS
(supersedes the old "our names only, never their labels" rule):

| Their concept | Our category |
|---|---|
| abyss | **ABYSS** |
| forest | **FOREST** |
| dessert | **DESERT** |
| temple | **TEMPLE** |
| city | **CITY** |
| island | **ISLAND** |
| crypt | **CRYPT** |
| mountain | **MOUNTAIN** |
| swap | **SWAMP** |
| wasteland | **WASTELAND** |

- Every unit and hero carries a `category` field (stamped in
  `game_state.gd`); families share their archetype's category.
- A codex screen will group owned cards under these ten headings
  (later pass — data is in place now).
- **Target ~30 cards per category** (units + heroes both count toward
  their category), including **~6 heroes per category**. When a
  category reaches 30, the agent decides which cards are heroes by
  looking at each portrait (user rule).
- **Prompt formula (user):** every portrait prompt = FULL CHARACTER
  SPEC — body, face, every armor/gear piece, weapon, pose, expression,
  palette, then the scene. Richly defined fighting-game-style
  characters like the reference, in our grim painterly look.
- **Style reference (user):** the loading screen of Mutants: Genetic
  Gladiators — equipped FIGHTER characters (armor, blades, guns,
  mutant warriors, dynamic poses). Similar energy for our portraits.
  **Never generate a cat** (user), and no lion-mask themes.
- **Character-first portraits (user, standing):** every portrait
  must FIT THE GAME — a character with presence (warrior, demon,
  mythic figure, ruler, humanoid creature with gear and identity).
  Never a plain animal portrait, never an object/prop scene.
- **Reclassifications (user):** hyakume (three-eyed lion) is a hero of
  FOREST; "the sulking" is a hero of TEMPLE (identity pending user
  confirmation).
- **Check Black Deck RE's heroes before naming any hero** (user rule).
  BDe's heroes are its 14 "Gods": Aqua, Eslin, EternalDawn, Gaia,
  IskJem, Kalam, Khaas, Marok, Nameless, Omuxumo, Ptoraos, Rhiza, Thaa,
  Torgin (game-ref/data/GodShard_GodAnimationCard_*.json) — all
  blacklisted. Heroes may be human, devil, or mythical creature, must
  look strongly cool, and must wear their CATEGORY's environment
  (abyss look for ABYSS, marsh for SWAMP, …) — user rule, 6 heroes per
  category counted inside the ~30.
- **Cultural legends program** (user rule): every nation's
  legendary/mythical figures become hero cards so a player who finds
  their country's legend loves the game — e.g. Hannibal and Dido
  (Tunisia/Carthage), Davy Jones, Leonidas, Joan of Arc, Genghis Khan,
  Thor, Sinbad, La Llorona, Cuchulainn. Sources: Wikipedia folk-heroes
  and national-myth lists, Carthage Magazine (Tunisian legends incl.
  Al-Kahina). Check BDe roster before naming. BARROW still needs its
  death-legend heroes (Ah Puch, Orpheus-style figures) next.
- **Tone: serious, grim, imposing — never cute or kid-oriented** (user
  rejected the kappa as too childish; no sly/cheeky mascot designs).
- Mythical/legendary creatures (bigfoot, samurai, giant devils, ...) are
  welcome as units and later heroes; check the 116-name Black Deck
  roster (`game-ref/data/Shard_*.json`) before naming any subject.

## Elements & equipment (user rule — noted for the equipment pass)

- **Not every card has an element.** No fire/frost/poison/lightning is a
  perfectly normal card, not a placeholder.
- **Equipment can grant an element/ability** to a card — certain gear
  guarantees the grant.
- **A card can carry TWO element themes at once.**
- **The portrait never changes** for element grants or dual themes: art
  belongs to the printed card, elements are game state (badges/pips on
  the card, never new art). Family variant art exists only for the
  printed elemental families themselves.

## Roster batches

| Batch | Contents | Status |
|---|---|---|
| 1 | Starter roster: wayfarer, warden, guard, scout, archer, lancer, slinger, veteran, bowyer | regenerated frame-free (9/10), wired into card draw; outline draws removed |
| 2 (next `c`) | Family variants: ember_scout, frost_archer, storm_slinger, grave_lancer — same composition as base, element palette swap | pending |
| 3 | Summon creatures: clockwork_sentry, thorn_beast, tide_wraith, cinder_imp, grave_choir, ash_colossus (legendary = coolest) | pending |
| 4 | Equipment art — **study Black Deck equipment first** (`game-ref` equipment icons/configs), then generate our six relics | pending |
| 5 | Replacement of any batch-1 image the user rejects | pending |

Nothing from `game-ref` ships; only style rules travel across.

## Equipment codex & Black Deck ability study (noted — user: "note that")

**BDe card abilities/skills (studied from `game-ref/source-code`):**
- 6 ability slots per card: `Attack, Passive1, Passive2, Hero, Foil, Trait`
  — upgraded with Rare/Epic/Legendary **Skill Tomes** (`SkillTome`,
  `SkillUpgrade`, hero vs unit skill buttons).
- `AbilityType` vocabulary (43): Fire, Frost, Lightning, Poison, Attack,
  Buff, Debuff, Damage, DamageMultiplier, Destroy, Dispel, Distribute,
  Evasion, Heal, ActiveHeal, Idle, ModifyAttackPattern/Value/Duration,
  Piercing, Protection, Resist, Resurrection, Shield, StatBuff,
  StatDebuff, Stealth, Summoning, SuppressAbility, SuppressEffect,
  Transformation, Trigger, ChainDamage, StatEffect, ForceMelee,
  ChangeControl, Focus, LimitEffectValue, PhaseOut, Trample, ChargeAltar,
  ModifyAltarDamage, BossShield, None.
- Named skill objects: RogueDagger, SupportParry, SupportPurify,
  TankArmor, WarriorSecondWind, MageLuck, GodPhaseOut, Trample,
  ChainDamage, Focus.
- Two ability layers: per-piece `Chest_artifacts_*` AND set-level
  `Set_<Ability>` badges (`Set_Fire`, `Set_Shield`, `Set_Thorns`, ...);
  `DeckCard.ArtifactSetBonus` on every card. Thresholds not in the dump
  → our 2/3/4-piece table stands.

**Our equipment system (35 pieces, 11+ sets):**
- Piece bonus = flat STR / % STR, or `fx` (shield, crit, protect,
  thorns, evade, lifesteal, regen) — scales +1/+2 per upgrade level.
- Set bonus at 2+ pieces on one card: +5/10/15% STR **plus** the set
  ability (`SET_ABILITIES`): elements (fire/frost/poison/lightning
  strikes), shield, protect, lifesteal, savage, piercing, stealth,
  thorns, chain.
- **UI icons (ability badges, set emblems, pips) are drawn on a FLAT
  MAGENTA background** (#FF00FF chroma-key, like equipment/magenta/) —
  the bg is deleted later so the icon can be placed small anywhere in
  the UI, the way BDe ships transparent sprites. No dark badge bg, no
  scene bg for these. Scan = edge magenta >=60% AND an inner 8-16%
  ring magenta >=60% (the inner ring catches inset scene boxes the
  edge scan misses), white <=10%. Batch status: abilities 18/18 done
  (batch1 shield/crit/protect/thorns/evade/lifesteal/regen/piercing/
  savage/stealth; batch2 chain/reaper/cleanse/resurrect/trample/taunt/
  summon/dispel). Queue: +22 set emblems, battle pips x7, codex x10,
  skill kit x10, UI misc x8.
- **Equipment icons show the EQUIPMENT ONLY** (user rule, after the
  Duelist Bracelet came back worn on a human wrist): no hands, no
  arms, no fingers, no skin, no body parts, no wearers, no straps
  wrapped around a limb — the item stands alone, floating/centered.
- **Never generate the same equipment twice** (user rule): every new
  batch gets fresh ids/names, asserted unique against the roster and
  the BDe Shard list before generation.
- Art rules for icons: square 1024, object-centered, **plain mood
  background only — never depict the ability**, rarity stars baked in
  (1–5 by rarity), spectacle scales with rarity, **no white border /
  frame / outline** (pixel-scan checked), every piece gets
  `data/equipment/<id>.json` via `tools/export_cards.py`.

**Equipment upgrades (user: "note that equipment is upgradable like in
Black Deck"):**
- Every piece is UPGRADEABLE in-game: cost 25×(level+1) coins
  (25/50/75), max level 3; flat pieces gain +1 STR/level, percent
  pieces +5%/level, fx pools +2/level and fx percentages +1/level.
- BDe parallel (studied): `ArtifactUpgradeWindow` + stat-preview
  popup, upgrade bars with **success/fail** gamble (`TriggerUpgradeArtifact`
  takes `resultIsSuccess` + `IGameRandom`); our version upgrades
  guaranteed — adopt the success/fail gamble only if the user asks.
- JSONs: `data/equipment/<id>.json` ×53 — every icon paired, fields
  complete (id, name, flat, percent, price, rarity, set, ability, fx,
  effect, icon); regenerated by `tools/export_cards.py`.
