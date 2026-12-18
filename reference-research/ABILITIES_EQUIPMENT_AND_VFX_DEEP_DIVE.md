# Abilities, equipment and combat presentation: deep research batch

Reference revision `16d344fad82b741779e8fe5505907d87e524aaca`. This pass reads C# enum and config declarations, systematically scans the ability-config class declarations, reviews selected equipment, combat UI and effect interfaces, and visually inspects eight texture assets. **It does not establish every individual card's abilities, complete equipment tables, formulae, exact visuals in motion, or sound playback.** Decompiler-generated empty/default-return methods and unsupported ISIL are not trustworthy gameplay implementations. Reference names in this report are research labels, not names/art to copy into Deck of Doom.

## 1. Ability system: composition rather than just a name

`unity-scripts/BlackDeck/BlackDeck/IConfigAbilityBase.cs` exposes an ability's tags/icons and localization, trigger types, target type/filter/priority/tags/count, turn and trigger limits, duration and duration type, probability, accuracy check, value/value source, suppression and death-removal flags. `unity-scripts/BlackDeck/BlackDeck/IConfigCard.cs` declares attack, two passive and leader ability lists; `IAbilitiesObjects.cs` models ability bundles by level/ascension. `IBattleCardEffect.cs` and `IBattleLogicsTrigger.cs` provide effect and trigger context.

This suggests an ability can be described along multiple independent axes: **when** it may trigger, **who** it may affect, **what** operation it represents, **how** values are sourced and **how long** it lasts. This is a schema-based analytical model, not a recovered runtime pipeline. The fact that a field exists does not prove every ability uses it, its evaluation order, or numerical behavior.

### Triggers and target vocabulary

The checked `ConfigEnums.cs` in `unity-scripts/BlackDeck.Core/BlackDeck/` declares 40 non-None trigger labels, including static, spawn, death, before/after attack or defend, kill, turns, damage, shield break, transform, reincarnation, parry and mode-specific boss/altar events. Other names are listed in the source enum. These labels do not prove their invocation order or whether a particular ability or character uses them.

Target-type labels include self, source, allies, other allies, enemies, all, altars and neighbor variants; target-filter labels include selected target(s) and neighboring variants. Value-source labels include source/target/owner current, maximum-named or modified power and trigger-related values; exact arithmetic and snapshots remain unknown. Four duration labels distinguish turn/enemy-turn and after-trigger forms, not verified tick semantics. Use this distinction when investigating edge cases: a buff sourced from an attacker, an ability owner and an event trigger target may be three different entities.

### Subtype-specific declaration evidence

All subtype files cited below are in `unity-scripts/BlackDeck.Config/BlackDeck/Config/` and inherit common ability config. The checked getters are default-return stubs, not actual values:

| Class | Additional declared fields | What remains unknown |
|---|---|---|
| `AbilityChainDamageObject.cs` | `maxBounces` | Selection, damage decay, repeats and bounce order. |
| `AbilitySummoningObject.cs` | summon source/card/count, opponent side, allow-deck, skill inheritance source | Actual spawn positions, eligibility, deck use and inherited stats. Combat summoning is separate from collection/banner summoning. |
| `AbilityTransformationObject.cs` | mode/card, inherit effects/damage/skills | Transform timing, identity, state transfer and whether it reverses. |
| `AbilityChangeControlObject.cs` | exchange and allow-deck | Team/slot eligibility, duration and restoration. |
| `AbilityResurrectionObject.cs` | resurrection turns | Eligible dead cards, timing, strength restored and placement. |
| `AbilityIdleObject.cs` | can-attack, show-UI flags | Whether any particular idle/stun-like effect cancels an action. |
| `AbilityHealObject.cs`, `AbilityActiveHealObject.cs` | skip-max-health-check flag | Actual heal amount, cap and activation. |
| `AbilityDestroyObject.cs` | exile flag and FX type | Whether a particular use bypasses protection or resurrection. |
| `AbilityDispelObject.cs`, `AbilitySuppressEffectObject.cs` | target tags and show-FX flag | Exact differences in removal/suppression, precedence and effects restored. |
| `AbilityModifyAttackPatternObject.cs` | additional-targets field | How pattern is modified or which positions qualify. |
| `AbilityModifyValueObject.cs`, `AbilityModifyDurationObject.cs`, `AbilityResistObject.cs` | target-tag lists | Which effects are modified, resisted or filtered. |
| `AbilityStatBuffObject.cs`, `AbilityStatDebuffObject.cs`, `AbilityStatEffectObject.cs` | stat-type selector | Application order, stacking, rounding and caps. |
| `AbilityTankArmor.cs` | armor chance | Eligibility, probabilities and reduction formula. The class name is not proof every tank has it. |
| `AbilityDistributeObject.cs` | nested ability list | Delivery, recursion, targets and order. |

Additional config types have names but no extra subtype fields in the inspected class declarations; behavior may live in inherited data or separate code. The full `AbilityType` enum inventory is appended below. It is **not** a list of verified character skills. A filename like `Skeleton_Fire.png` or an ability named `SupportPurify` cannot establish a real character's kit, class, potency or visual sequence.

### Design consequences for our GDScript

- Model definitions separately from effect instances. Keep owner/source/target/event context, stable IDs, rule version, remaining duration, expiry boundary and stack key explicit.
- Resolve actions via a documented order; define deterministic target selection, stat snapshots, chance/RNG, suppression, death, simultaneous results and bounded chains. Do not mistake this proposal for Black Deck's verified order.
- Test interrupted/invalid actions, no legal target, a dead or transformed source, multiple effects of the same kind, reflect/retaliation loops, simultaneous deaths, revive and control change. Fail safely and record why. Only add abilities we can explain and test; leave unsupported reference details unknown.

## 2. Equipment: observed schema and decisions still needed

### Structure and stats

`unity-scripts/BlackDeck/BlackDeck/IDataModelEquipment.cs` declares unique item ID, slot, rarity, rank, level, attributes and set ID; `IDataModelEquipmentAttribute.cs` declares attribute type, value, level and percent flag. Card instance `IDataModelCard.cs` has an equipment list. `EquipmentSlot.cs` names Sword, Helmet, Shield, Gloves, Chest, Foot, Ring, Necklace, Banner and Foil. Enum membership alone is not proof that all slots are active or equipable for all characters.

`EquipmentAttributeType.cs` names flat strength, strength percent, melee/ranged/hero/faction-specific strength percentage categories, critical chance and critical damage. These names identify allowed enum values, not the magnitude, applicability, combination or rounding of a real item. Separate `EquipmentRarity.cs` names Common, Uncommon, Rare, Epic and Legendary; this is equipment rarity, not automatically character rarity or rank.

### Generation, upgrading and sets

- `IConfigEquipmentPrimaryStatGeneration.cs`: `GetValue(rank, level, slot, attributeType)`.
- `IConfigEquipmentSecondaryStatGeneration.cs`: `GetValue(rank, slot, attributeType, attributeLevel, random)` and `GetLevel(rarity, level, index, slot)`.
- `IConfigItemGenerationDefinitions.cs`, `IConfigItemGenerationWeights.cs` and `IConfigEquipmentTable.cs` expose generation lookups, random-weight, buy/sell/level-up price and attribute-level queries.
- `IFeatureLevelUpEquipment.cs` declares upgrade options, price, maximum primary value, attribute unlock and max-level queries. It does not show the actual chances, caps, failure behavior or costs.
- `IConfigSetEquipment.cs` declares piece-count-to-bonus, effects, abilities and auto-equip weights. `IFeatureEquipmentCollection.cs` declares equip/unequip, set membership, slot locks, sell, auto-equip and undo queries. These APIs do not prove a particular set threshold, objective function or undo guarantee.
- `EquipOrUnEquipEquipmentRequest.cs` carries lists of equipment IDs, a card ID, destroy/all flags and source; `LevelUpEquipmentRequest.cs` carries equipment ID and optional card ID. `SellEquipmentsRequest.cs` carries IDs. A request schema does not establish atomicity, whether destruction occurs for normal changes, or server authority.

**Project design:** implement identity and safe equip/unequip transactions, compatibility rules and one shared derived-stat calculator before auto-equip. Provide explicit flat/percent application order, rounding, set stacking and validation in project rules; any provisional numbers are ours. Preview gear and set changes and protect against duplicate assignment, stale state, full inventory, interrupted writes, upgrade failure and double submissions. Portrait artwork's equipment is not the same thing as equipped inventory.

## 3. VFX, animation, lighting and sound

### What C# names establish

- `unity-scripts/BlackDeck.UI/BlackDeck/UI/BattleWindowFX.cs` holds per-card damage/FX maps, and overloads for particle, canvas and animation effects, plus front-layer selection and ordering. This is evidence of separate effect categories and layer-related APIs, not a verified live render order.
- `CardEffectsUI.cs` declares dictionaries by particle/canvas/animation type, follow-target controls and pool callbacks. `CardEffectUIData.cs` stores a follow target and effect category. `ParticlePlay.cs` declares play/stop, disabling/destroy timing, speed multiplier and cancellation-related API. Empty bodies prevent inferring actual pool sizes, lifetimes or timing.
- `BattleCardUIFields.cs` has light-border image/canvas, shield, ability icons, HP, phase-out counters and damage/deflect components. `BattleCardUIFX.cs` declares status overlays using an image and `UIDissolve` plus tween; this supports a texture/mask-based effect route, not an observed shader animation.
- `BattleWindowAnimation.cs` declares melee/ranged movement, projectile, hit/full callbacks, scaling and shakes. `unity-scripts/BlackDeck/BlackDeck/IConfigFightAnimationData.cs` separately declares forward/back speeds, scale, easing, target shake and UI shake parameters; exact configured values and choreography remain unavailable.
- `BattleCardUIDamageEffect.cs` declares a text element, scale/alpha tweens and target; `BattleCardUIDeflectEffect.cs` declares movement/alpha tween. This suggests floating feedback components; exact wording, duration and color are unknown.
- `ConfigEnums.cs` groups particle effects into damage/element, boost, heal, death, revive, summon, transformation, support and square-named variants; persistent canvas categories include shield, target, glow and stealth. Projectile types include elemental ball/wave names. These are a taxonomy, not evidence that every effect plays or that a name maps to one specific character.

### Eight inspected static images

All below are in reference `images/`; inspected visually, not imported. Static textures don't reveal timing, shader blending, opacity or real in-game usage.

| Asset | What is actually visible |
|---|---|
| `Fire_texture.png` | Dark red rocky ring with bright orange/yellow lava-like cracks around a textured center. |
| `Frost_texture.png` | Bright cyan/blue crystalline frost texture with darker center. |
| `Poison_texture.png` | Mottled saturated green, bubble-like areas. |
| `Lightning_texture.png` | Bright magenta/purple field with branched white lightning surrounding a central area. |
| `Element_shield_texture.png` | Warm gold/cream hexagonal honeycomb pattern. |
| `Light_spark.png` | Very pale/white glow-like image; visible intensity depends on transparency/background. |
| `CardSummonInnerLight.png` | Very pale/white soft radial light-like image; its actual blend/animation was not observed. |
| `Lightning_arrow.png` | A stylized silver arrow on a purple lightning-backed square image. It cannot be assumed to be the in-motion projectile. |

`audio/` contains files named `MeleeAttack.wav`, `RangeAttack.wav`, `Damage.wav`, `Fire.wav`, `Frost.wav`, `Poison.wav`, `Lightning.wav`, `ShieldDestroy.wav`, `Buff.wav`, `Debuff.wav`, `CardResurrection.wav`, `Transformation.wav` and summon cues. **Filenames only:** no audio was listened to or timed in this pass.

### Original project presentation plan

Use original authored assets and Godot 4.7: distinct layers for card/frame, persistent status, incoming/outgoing projectile, impact flash, numbers/icons and ambient background. Event data should drive the presentation so preview, skip and fast-forward cannot grant damage twice. Respect the user's current no-unit/hero-portrait direction: use placeholder cards and readable frame effects.

Create restrained color/shape-coded variants plus text/icons (never color alone); support reduced motion, reduced flashing and camera-shake controls. Budget overlapping effects, pool reusable nodes, cancel safely on scene exit, maintain legibility at 1920×1080 and future phone layouts, and profile on target hardware. GDScript owns gameplay; shader/GPU or C/C++ VFX may be used where appropriate. Avoid claiming that a particular shader, glow, bloom, timing, sound or pacing duplicates the reference until visually/audibly verified.

## 4. Validation and unresolved work

1. Find actual serialized ability/card/gear datasets and their loader; map each owned character to specific ability IDs, stats, equipment restrictions and level tables.
2. Recover or observe the action pipeline: trigger ordering, damage/heal/shield calculation, target rules, stacking and durations, then build small reproducible fixtures. Current C# implementations often have stub bodies.
3. Inspect actual scene materials, effect prefabs, animation clips and sound playback in context where available; static texture examination and filename inventories aren't motion/audio reviews.
4. Build our original event-driven GDScript effect prototypes alongside tests, with visual placeholder feedback, once explicit design values are chosen. Test effects and gameplay independently and verify graphical behavior on Godot 4.7.

## Appendix: exact ability-type enum inventory

Extracted directly from `unity-scripts/BlackDeck.Core/BlackDeck/ConfigEnums.cs`. Labels are enum names, not verified behavior, roster assignments, ability descriptions or production implementation.

| ID | Enum label |
|---:|---|
| 0 | `None` |
| 1 | `Attack` |
| 2 | `Buff` |
| 3 | `Debuff` |
| 4 | `Fire` |
| 5 | `Frost` |
| 6 | `Lightning` |
| 7 | `Poison` |
| 8 | `BossShield` |
| 9 | `Damage` |
| 10 | `Destroy` |
| 11 | `Dispel` |
| 12 | `Distribute` |
| 13 | `Evasion` |
| 14 | `Heal` |
| 15 | `Idle` |
| 16 | `ModifyAttackPattern` |
| 17 | `ModifyValue` |
| 18 | `ModifyDuration` |
| 19 | `Piercing` |
| 20 | `Protection` |
| 21 | `Resist` |
| 22 | `Resurrection` |
| 23 | `Shield` |
| 24 | `StatBuff` |
| 25 | `StatDebuff` |
| 26 | `Stealth` |
| 27 | `Summoning` |
| 28 | `SuppressAbility` |
| 29 | `SuppressEffect` |
| 30 | `Transformation` |
| 31 | `Trigger` |
| 32 | `ChainDamage` |
| 33 | `StatEffect` |
| 34 | `DamageMultiplier` |
| 35 | `ForceMelee` |
| 36 | `ChangeControl` |
| 37 | `Focus` |
| 38 | `LimitEffectValue` |
| 39 | `PhaseOut` |
| 40 | `Trample` |
| 41 | `ChargeAltar` |
| 42 | `ModifyAltarDamage` |
| 43 | `ActiveHeal` |
| 44 | `WarriorSecondWind` |
| 45 | `TankArmor` |
| 46 | `MageLuck` |
| 47 | `SupportBuff` |
| 48 | `SupportPurify` |
| 49 | `SupportParry` |
| 50 | `RogueDagger` |
