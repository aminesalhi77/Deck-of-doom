# Deck of Doom — Game Rules & Mechanics

This document records the gameplay design for Deck of Doom. The mechanics are a Black Deck-style reference; the game's artwork, interface, names and assets must remain original.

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
- **Dungeons:** Farm Artifacts, Soul Stones, Coins and Gems.
- **PvP Arena:** Fight other players' decks, climb ranks and earn medals. Medals buy permanent account-wide faction buffs in the Town Hall.
- **Treasure Tower:** Daily climb with traps, power-ups and escalating loot.
- **Guilds and bosses:** Daily Guild Bosses and Guild Wars.

## 8. Implementation direction

- Build incrementally, one part at a time.
- Use **GDScript** for gameplay and game logic.
- Reserve **C/C++** for VFX, visual effects and performance-sensitive systems where it is useful.
- Do not copy Black Deck artwork, logos or interface assets.
