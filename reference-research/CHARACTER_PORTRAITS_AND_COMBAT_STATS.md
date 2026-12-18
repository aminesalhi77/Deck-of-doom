# Character portraits, combat stats and equipment: visual and C# study

Reference: `black_deck_re` revision `16d344fad82b741779e8fe5505907d87e524aaca`. This pass visually inspected individual reference images and compared related C# declarations; it did not establish a complete roster, inspect every image, or recover per-character gameplay configs. **The user correctly pointed out that the roster must not be treated as all-human.** Reference names below are asset filenames, not verified localized display names. Reference images are not added to the project or used as production artwork.

## 1. Directly inspected portraits

All files below are under the reference `images/` directory. Each was opened and visually inspected. These are pictures, not evidence of a character's equipped inventory, abilities, stats, rarity, class, summonability or exact faction. The portraits have rounded corners and vivid, painted-fantasy color, but do not themselves show the full gameplay card frame or battle UI.

| Asset | Visible visual subject and features |
|---|---|
| `Archer_Default.png` | Gray-skinned, wide-eyed hooded archer; green and gold clothing, mask, orange bow and quiver on cyan/blue. |
| `Alina.png` | Blue-skinned horned humanoid figure with purple hair, red eyes, gold headpiece and red-black outfit. |
| `Arthur.png` | Dark-haired human-like knight with sword, ornate armor and red cloak. |
| `Golem_Default.png` | Massive blocky stone figure with moss and a glowing golden central eye/core. |
| `Goblin_chieftain_Default.png` | Green goblin-like character in bulky blue-gray mechanical armor, spikes and orange/red backlight. |
| `Mini_dragon_Fire.png` | Small red horned dragon with wings, breathing bright fire. Fire is visible art; it does not establish its combat effect. |
| `Mimic.png` | Closed wooden, metal-bound chest; the picture alone does not show whether it transforms, attacks or is a playable card. |
| `Rat_king_Default.png` | Crowned anthropomorphic rat with royal red cloak and a sword. |
| `Pegasus_Default.png` | White winged horse with gold face armor against a sky. |
| `Shaman_Default.png` | Skull-faced, horned figure in a red/orange collar holding a staff. |
| `Skeleton_Fire.png` | Skeleton with burning eyes and flaming sword, armor and glove. No ability mechanics can be inferred from the flames. |
| `Undead_bear_Default.png` | White bear-like creature with bright eyes, bared teeth and armored shoulders. The filename suggests undead, but the art cannot establish its gameplay tags. |
| `Werewolf_pre_Default.png` | A startled human-like figure holding a pitchfork. Despite the filename, the displayed figure is not visibly a wolf; do not assume a transformation mechanic. |
| `Priest_Default.png` | White-haired human-like figure with round glasses, book, white vestment and glowing cross. The image does not prove a healing ability. |
| `Siren_Default.png` | Blue aquatic humanoid with fin-like purple features and scales, surrounded by water. |
| `Lizard_Poison.png` | Large green lizard-like creature surrounded by glowing green liquid; filename/appearance does not prove a poison effect. |
| `Monkey_Poison.png` | Monkey-like fighter wielding a gold staff and a green glowing orb. |
| `Alchemist_Poison.png` | Masked human-like alchemist with luminous green goggles and vials. |

A dimension scan found **66** image candidates at least 400×500 with width/height between 0.60 and 0.85, including offers and non-character images; this is only a shape filter, not a roster count. The inspected 704×928 PNGs include figures, monsters and objects. Some reference imagery also uses spritesheets rather than complete portraits; the `BloodQueen.png` sampled in the previous pass is a sheet of parts, not a finished portrait.

### Visual design lessons for our original cards

- Build a diverse roster of humans, humanoids, creatures, constructs and unusual entities—not only human heroes. Silhouettes and visual identity should be distinct even at small card sizes.
- Fantasy exaggeration, readable faces/eyes, prominent props and a strong color theme communicate character at a glance. The portrait and gameplay class are separate data; a creature can fill any deliberately designed role.
- Preserve original project identity: do not reuse reference names, compositions or art as our finished characters. During the current improvement pass, keep hero/unit portraits out of the game and use placeholders, as the user requested earlier. A one-off visual test was offered previously but no candidate was selected/saved; there is no approved production portrait.
- Actual collection/battle cards layer UI over/around the underlying portrait. `unity-scripts/BlackDeck.UI/BlackDeck/UI/CardUI.cs` declares level, stars, attack/faction/unit/class icons, HP bar, equipment pictogram and rarity frame states. These are available components, not proof all are visible in all contexts or their exact layout. Need original screenshots or trustworthy runtime evidence for placement.

## 2. HP, strength and attacks: what the C# actually establishes

- `unity-scripts/BlackDeck/BlackDeck/IConfigCard.cs` declares `Strength`, `StrengthMod`, `Accuracy`, `SpellBlock`, `CriticalChance`, `CriticalDamage`, `AntiCriticalChance`, `AntiCriticalDamage`, attack type, target count and pattern. `IDeckCard.cs` exposes base and modified strength plus named modifier sources. These are **schema fields**; the real values and calculation order for the pictured assets are not known.
- `unity-scripts/BlackDeck/BlackDeck/IBattleCardState.cs` exposes `StrengthMax`, `StrengthCurrent`, `StrengthModified`, damage received/caused and methods named `MaxHeal` and `MaxDamage`. The battle UI's `BattleCardUILogic.cs` declares `UpdateHpValue` and HP color updates. These support a strength/current-value model and HP-related presentation. They do **not** prove HP and attack are separate numbers, that they are identical, or the exact damage formula. Determine the relationship from trustworthy code/data and observed combat before naming our rules after it.
- `unity-scripts/BlackDeck/BlackDeck/IBattleCardDamageInfo.cs` models a value and flags for evasion, block, parry, critical and tank armor. It does not define success probabilities, mutual exclusivity or order.
- `unity-scripts/BlackDeck.Core/BlackDeck/ConfigEnums.cs` includes attack types melee/ranged/flying/magic and attack patterns default/cross/vertical line/horizontal line/random/all; `IBattleLogicsFields.cs` has pattern-based target queries. Neither specifies which inspected character has which configured type, nor how a pattern is resolved.
- `IConfigAbilityBase.cs` declares trigger, target, duration, chance and effect-value fields, and `IConfigCard.cs` provides attack/passive/leader ability collections. The data tables linking those definitions to actual illustrated characters were not recovered.

**Project design:** retain separate fields for base, derived and current values and explicit attack profile, but do not impose a speculative attack-versus-HP relationship. Test shields, effects, current/max changes and combat order against our documented rules once chosen. Exact reference stats/skills for the pictures above remain unknown.

## 3. Equipment: ownership and effects

- `unity-scripts/BlackDeck/BlackDeck/IDataModelCard.cs` exposes an equipment list on a card instance. `IDataModelEquipment.cs` exposes item ID, slot, rarity, rank, level, attributes, set ID, faction, display metadata and scoring/attack-type/faction queries. This indicates equipment records and links in the model; it does not establish all actual restrictions.
- `unity-scripts/BlackDeck/BlackDeck/IDataModelEquipmentAttribute.cs` declares attribute type, level, value and whether it is a percentage. `IConfigEquipment.cs` exposes primary/secondary generation configs, weights, slot locks and non-stack/non-hero tags. We cannot infer exact stat distributions or generation and restriction rules from field names alone.
- `unity-scripts/BlackDeck/BlackDeck/IConfigSetEquipment.cs` exposes `CountToBonus`, effects and abilities; `IConfigEquipmentElement.cs` associates a slot with icon/name. Set sizes, bonuses and active slot unlocks require actual configs. The slot enum contains sword, helmet, shield, gloves, chest, foot, ring, necklace, banner and foil, but enum presence doesn't prove every character can equip each one.
- A sword, staff or armor **painted into a portrait is not proof that it is a separately equipped inventory item** or that it changes when gear is equipped. Conversely the same equipment model might apply to nonhuman cards; which cards can actually equip what is still unknown.

**Project design:** equipment should use independent item IDs, explicit slots, validated compatibility, data-driven stat modifiers and set definitions. Preview derived-stat changes before confirmation. Decide creature equipment presentation independently; avoid requiring humanoid body shape. Atomic moves, rollback and save safety must be implemented and tested before claiming they exist.

## 4. Practical next research

1. Locate the actual card config or loader connecting portrait image IDs to playable definitions, numbers, abilities and sources. The limited top-level JSON scan in `SUMMONING_AND_CHARACTER_RESEARCH.md` did not find those tables; nested, bundled or remotely loaded data is still possible.
2. Trace how `StrengthCurrent` and UI HP are updated, and how attack value and equipment modifiers are combined; decompiler stubs cannot establish a formula.
3. Inspect more portraits, UI states and non-portrait VFX/audio; distinguish spritesheets and offers from card portraits and keep a count of only individually viewed files.
4. Implement original character/creature definitions and safe owned-instance equipment in GDScript after the rules/data model is specified. Keep current placeholder-only visual direction until the user changes it for production.
