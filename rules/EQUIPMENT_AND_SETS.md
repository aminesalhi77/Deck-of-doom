# Deck of Doom — equipment, accessories and sets

## 1. Status

This expands `../GAME_RULES.md` sections 5, 10 and 12. Project design targets are not necessarily verified reference rules. Source snapshot and investigation: `../reference-research/CARD_PROGRESSION_EQUIPMENT_DEEP_DIVE.md`. Actual item-generation tables, upgrade prices, lock thresholds, set rules and numerical formulas remain unknown.

## 2. What the reference snapshot actually declares

- Current-snapshot `unity-scripts/BlackDeck/BlackDeck/EquipmentSlot.cs` names `Sword`, `Helmet`, `Shield`, `Gloves`, `Chest`, `Foot`, `Ring`, `Necklace`, `Banner`, `Foil`, plus `None` and `Count`. Names/values in an enum are not proof that every slot is equippable, appears simultaneously, is available to every card or is unlocked at a particular rank. `Foil` must not be silently counted as a normal item slot.
- `EquipmentRarity.cs` in this pinned snapshot names Common, Uncommon, Rare, Epic and Legendary, plus None. It does **not** contain Mythical. This does not settle later versions or distinguish all other rarity systems. The earlier note about Mythical gear is unverified for this snapshot and should not be implemented as a confirmed reference fact.
- `EquipmentAttributeType.cs` declares flat/percent Strength, conditionally named melee/ranged/hero/faction Strength percentages, and crit-chance/damage bonuses. Those names do not establish stacking, applicability, percent units, cap, formula or roll values.
- `IDataModelEquipment` and the model declare unique ID, slot, rarity, rank, level, attribute configuration, attribute list and set ID. `IDataModelEquipmentAttribute` has type, level, value and percent-display information. The set config has a `CountToBonus`, effects and abilities; a lock-slot config has slot, lock type and value. Getters and methods are stubs; no concrete settings were recovered.
- Primary-stat config has a lookup by rank, level, slot and attribute; secondary-stat config exposes rarity/level/index/slot and an RNG-accepting value query. These are dimensions and method signatures, not proof of roll ranges, uniform probability, scaling or unlock intervals.

## 3. Project targets and unresolved slot rules

- `GAME_RULES.md` currently proposes six artifact slots and up to three accessory slots, with a rank/star-related accessory limit. Treat this as a project target needing verification/finalization; an enum and UI slot names are not enough to verify the proposed unlock schedule.
- Before implementation, decide the exact typed slots, eligibility per card, whether the same set can occupy accessories, and whether foil is a separate progression state. Use original item names and designs. A slot must describe what it accepts; a count alone cannot prevent equipping two helmets.
- Determine whether locking is keyed by rank, ascension, account progress or another rule, and provide a visible explanation. Avoid converting a locked slot's contents into a silent permanent stat bonus.

## 4. Item identity, inventory and equipping

- **Our design requirement:** item definitions describe possible slot/set/stat categories. Owned items have independent unique IDs, rolled or fixed stat values, rank/rarity, level and an optional owner/slot. Two items with the same definition are still different instances.
- On equip, validate inventory ownership, target card eligibility, slot compatibility, locks and whether an item is already equipped elsewhere. Specify whether the player is prompted to swap, automatically unequips the other item, or rejects the move. Preview both the incoming and displaced items.
- On unequip, card deletion/evolution and inventory overflow, define where each item goes. Never silently duplicate, discard or delete equipment. Choose any unequip cost explicitly; it is not established by the current reference study.
- Display clear equipped/selected/locked/favorite status, full stat breakdown, set progress and upgrade costs. Make drag, click, keyboard and future touch paths share the same validation.

## 5. Primary, secondary and set effects

- Define each attribute's unit and applicability. For percentage bonuses, specify the base to which the percent applies, which bucket it enters, aggregation, rounding and maximum/minimum. For conditional bonuses, explain the attack type/faction/type requirement and whether it is evaluated before or during battle.
- A set bonus must specify the required number of **eligible equipped pieces**, effects/abilities, stack policy, and treatment of duplicates or mixed sets. Show progress even before a threshold is met. Recalculate once when equipment or eligibility changes, using the same stat calculator as combat.
- **Open:** threshold values, which effects can stack, whether one item can satisfy more than one set, and whether a set-granted ability changes existing ability slots. Do not derive these from `countToBonus` alone.

## 6. Upgrade and generation

- **Reference observation:** upgrade interfaces expose price, max level, attribute unlock, chance-key and preview queries; item generation is configuration/weight based in the type model. Lifted handlers contain many unsupported instructions. The presence of a chance key is **not proof** of a particular success chance or whether an upgrade can fail.
- **Project target:** artifacts upgrade with currency; prior +16–+24/Mithril details are not validated. Choose an original upgrade cap, prices, required materials and success/failure policy only after evidence or explicit balance decisions. Do not apply the current simplified `MAX_UPGRADE = 3` as reference data.
- **Our transaction requirement:** show current and projected stats, cost, any disclosed probability and failure consequences. Revalidate item, currency, cap and RNG at commit. Consume at most once; rejected/canceled upgrades do not spend. A save failure must not leave the account in a misleading partially upgraded state.
- If random generation is adopted, define weighted pools, eligibility filters, seed source, duplicate policy and reproducibility. A UI preview should not secretly reroll the item.

## 7. Present project state and tests

`../scripts/game_state.gd` currently has three fixed unique artifacts, one owner mapping per item, a six-item-per-card count cap, simplified +0–+3 upgrades and a local flat/percent Strength formula. It does not implement typed gear slots, accessory slots, set bonuses, independent duplicate item instances, primary/secondary rolls or the reference upgrade system. These are implementation gaps, not evidence that the reference works the same way.

Required tests:

1. Slot mismatch, locked slot, item equipped elsewhere, swap/unequip and a full inventory; no item duplication/loss.
2. Two copies of the same item definition can have different IDs, upgrades and owners; save/load preserves both.
3. Set bonus activates/deactivates correctly at each deliberately chosen threshold, including mixed sets, card rank changes and moving a piece.
4. Conditional, flat and percent stats follow the documented order; UI preview, saved state and battle snapshot agree and rounding is deterministic.
5. Insufficient currency, max upgrade, invalid ID, double click, RNG failure if adopted, and save failure do not produce partial or duplicate charges.
6. Unknown or migrated item data produces a safe recoverable state; Godot 4.7 PC UI and a later phone layout get separate interaction/accessibility tests.

## 8. Auto-equip, undo and progression interactions

- The reference exposes deck auto-equip and undo interfaces and an item-upgrade request containing equipment ID and optional card ID. It does not establish the auto-equip objective, success rate, or undo behavior. A feature-layer upgrade method has an upgrade-option parameter not present in the inspected request shape; trace the actual pipeline before drawing conclusions.
- If Deck of Doom implements auto-equip, preview each move and explain any removal from another card. Snapshot item ownership/slots before applying; permit undo only while that snapshot remains valid, otherwise explain the conflict rather than duplicating items.
- Explicitly define what happens to equipment when a card is selected for evolution, trait sacrifice, fusion or conversion. A preview must include affected item owners and inventory-capacity consequences; rejected operations must not leave orphaned or duplicated gear.
