# Deck of Doom

Open `project.godot` in **Godot 4.2 or newer** and press **F5**. The default PC interface uses a 1920 × 1080 landscape design canvas, opens maximized, and scales proportionally to the window. On other aspect ratios, unused space is letterboxed rather than stretching the artwork.

## Play the current campaign

1. Open **Deck** to choose exactly eight units. The hero is fixed. Tap a selected unit to remove it, then tap another to add it; units enter battle in selection order. Your lineup is saved locally.
2. Open **Campaign**, then select an unlocked stage. Three stages are currently available; winning a stage unlocks the next. Progress is saved in `user://deck_of_doom_save.json`.
3. Open **Items** to equip your three starter artifacts to a hero or unit. Use the arrows to choose a card; equip moves an artifact from its previous owner. Upgrades cost coins.
4. Tap **Attack** to attack the enemy front card. After your attack and any immediate replacements, the enemy takes its turn. Back retreats without awarding progress.

Each side starts with one hero and eight units. One unit per side is active in this first combat implementation. Strength is both damage and health. Melee attackers take simultaneous retaliation equal to their target's Strength before damage; ranged attackers take no retaliation. Defeated units are immediately replaced in lineup order. A hero can be attacked only after all units on that side are defeated. The battle ends when a hero dies; simultaneous hero deaths count as a PvE defeat. First victories award 60, 90, and 120 coins for stages 1–3; replay wins award 20 coins. Replaying cleared stages is allowed. Some units carry an element and apply its effect when their attack leaves the target alive; a card is immune to its own element. To change your lineup order, remove and re-add units in the desired order.

Drag the world or use the on-screen arrows / left and right keys to explore. Drifting fog, embers, and a campaign glow animate the world; reduced motion freezes or disables these effects. Shop and quests are navigation placeholders, not playable systems yet. Use the bottom navigation bar or keys 1–4 to open World, Campaign, Deck and Artifacts; Space attacks in battle. Open battle history with **H** or the History button; use the mouse wheel or arrow keys to scroll and Escape to close it. Escape returns to the world; leaving an active battle asks for confirmation. Use the **Motion: Full/Reduced** control in the top bar to disable screen fades, pulsing particles and attack flashes; the preference is saved locally. The coin balance is functional; gem and energy amounts remain placeholders.

## Artifacts and rewards

Items provides three unique starter artifacts: Ashen Blade (+2 Strength), Warden Plate (+3 Strength), and Rune Seal (+10% of base Strength, rounded down). Each artifact belongs to at most one card; selecting it on a different card moves it. Cards support up to six artifact slots. Artifacts upgrade to +3 for 25, 50, then 75 coins. Each upgrade adds 1 to a flat bonus or 5 percentage points to the Rune Seal. Percent bonuses add together and apply to the card’s base Strength; flat bonuses are added afterwards. Equipped bonuses apply at battle start and to the card’s maximum Strength.

These starter artifacts and stage rewards are initial balance values, not the complete planned loot, set-bonus, accessory, or gear progression systems. Coins, equipment, artifact levels, lineup and stage progress are saved locally. Older saves without these fields default to zero coins and unequipped starter items.

## Elemental effects

- **Fire and poison:** each deals 2 Strength at the start of the affected card’s turn for two turns. They can coexist.
- **Frost:** skips the affected card’s next action.
- **Lightning:** silences passive abilities for two actions. Gate Veteran has the initial Regenerate passive, restoring 1 Strength at the start of its action up to its original Strength. Silence suppresses this healing.
- Effects refresh rather than stack when reapplied. Effects tick before acting; a unit defeated by damage over time is replaced but loses that action. These durations and values are initial implementation choices because the rules do not specify exact numbers.

Element icons on the left of a battle card show its innate element and immunity; icons and numbers on the right show active effects and remaining actions. Desktop battles use each card’s rarity frame with a softly pulsing, color-matched halo; elemental status icons have their own light cues, and attacks trigger a brief flash. Rarity is currently visual metadata only, not a full card-progression system.

## Current scope

This is an incremental implementation, not the complete game in `GAME_RULES.md`. Three campaign stages, starter cards, deck selection, sequential battles, and local progress are implemented. The hero, eight starter units and the Hollow enemies have separate character portraits; two reserve units still use an icon fallback. The enemy portrait is shared across the currently implemented enemy cards. Basic elemental effects and one Regenerate passive are implemented. A first coin reward loop and three equippable, upgradeable artifacts are implemented. Further passive skills, artifact sets, accessories, the broader economy, account systems, and other destinations are not implemented yet. Campaign and starter card values are initial balance values. No C/C++ code is currently required; gameplay and UI behavior use GDScript.

The battle UI deliberately has one attack action per turn and a single front unit per side. This is the current concrete interpretation of rules that do not specify a battlefield size or targeting flow; it can be expanded as battle design develops.

## Tests

After importing the project in Godot, run:

```sh
godot --headless --path . --script res://tests/desktop_smoke.gd
godot --headless --path . --script res://tests/hub_smoke.gd
godot --headless --path . --script res://tests/battle_smoke.gd
godot --headless --path . --script res://tests/progression_smoke.gd
```

The tests cover desktop transitions, the saved motion preference, desktop and hub navigation and battle history, combat, elemental effects, equipment, rewards and save round-trips. They do not substitute for an actual playthrough or visual testing on devices.
