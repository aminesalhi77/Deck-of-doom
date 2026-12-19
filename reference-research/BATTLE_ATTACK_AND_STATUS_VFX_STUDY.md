# Battle attack choreography and status-effect presentation study

Scope: how `black_deck_re` (rev `16d344fad82b741779e8fe5505907d87e524aaca`) declares its
attack presentation — melee lunge, ranged projectiles, per-element attack visuals, the
target's received status visuals and how status duration is shown as it reduces each turn —
plus neighbouring presentation facts worth carrying into pass 8.

Evidence tags: `[C# declaration]` = named API/field in the exported source; `[asset hierarchy]`
= node names read from an exported GLB's JSON; `[asset metadata]` = file header/filename;
`[research doc]` = a fact already recorded in this folder's earlier studies;
`[project proposal]` = our own Deck of Doom design. Exported method bodies are stubs: no
reference timing, easing value, tween duration or call order was recovered, and no reference
animation was played.

## 1. Attack choreography: the C# API surface

`unity-scripts/BlackDeck/BlackDeck/IBattleWindowAnimation.cs` `[C# declaration]`:

| Method | Signature facts | What it establishes |
|---|---|---|
| `BaseAttack` | `(attackCardUI, targetCardUI, teamType, onCompleteHit, onCompleteFull)` | Melee = attacker-card motion toward the target with **two callbacks**: a hit moment and a full-completion moment (windup → impact → recovery envelope). |
| `RangedAttack` | `(attackCardUI, targetCardUI, teamType, ParticleArrowType type, onCompleteHit, onCompleteFull)` | Ranged keeps the same two-phase callback contract but selects a typed projectile. |
| `AttackScale` | `(cardUI, float duration)` | The attacker card scales during the attack, with its own duration. |
| `EffectArrow` | `(RectTransform\|Vector3 start, finish, ParticleArrowType, onCompleteHit, bool overhead = false)` | Projectiles are start→finish tweens; an **overhead** flag selects an arcing path variant. |
| `ScaleShakeAnimation` | `(cardUI)` | The struck card gets a combined scale + shake reaction. |
| `ShakeUI` | `(bool full = true)` | Whole-window shake, with a `full` intensity switch. |
| `ShakeUIGuildBossAttack` | `()` | A separate, boss-specific UI shake profile. |
| `MoveToPositionFast` | `(cardUI)` | Card snap-to-slot presentation (reposition without tween). |
| `MoveToPosition` | `(cardUI, teamType, float duration, float startAngle, onStart, onFinish)` | (implementation class) moves with a duration **and a start angle** — cards travel along an angled path, not a straight slide. |

`unity-scripts/BlackDeck/BlackDeck/IConfigFightAnimationData.cs` `[C# declaration]` — the
tunable parameter names that define the choreography (values not exported):

- Melee (`_M` suffix): `SpeedForward_M`, `SpeedBack_M`, `ScaleForward_M`, `ScaleBack_M`,
  `EaseForward_M`, `EaseBack_M` — separate forward/back **speeds, scales and easings** for
  the lunge out and the return.
- Ranged (`_R` suffix): `Speed_R`, `Ease_R`, `Scale_R`, `ScaleTimeForward_R`,
  `ScaleTimeBack_R`, `ScaleDelay_R` — projectile timing plus a delayed attacker pulse.
- Target reaction: `ScaleTarget`, `ScaleTimeTarget`, `ShakeTimeTarget`, `ShakePowerTarget`,
  `ShakeVibrateTarget` (shake has duration, power and a **vibration count**).
- Window shake: `ShakeDurationUI`, `ShakeStrengthUI`, `ShakeVibrateUI` (+ a Guild Boss
  profile with extra `GuildBossShakeRandomnessUI`).
- The library used is DOTween (`using DG.Tweening`) `[C# declaration]`.

`BattleWindowAnimation.cs` `[C# declaration]` confirms the class holds
`List<Tween> _animations`, a `_cameraIsShake` guard, `ResetElement()`/`Setup(config)` lifecycle,
a `CreateArrow(parent, start, finish)` factory returning `ArrowsParticlesUI`, and a
`ResetWindowPosition()` — **all bodies are empty**, so pooling policy and exact choreography
remain unknown.

**Consequence for pass 8:** the reference's *shape* of a melee hit is: attacker scales and
travels forward (per-side speed/easing), target scales+shakes (vibrate count), window shakes,
two callbacks split impact from recovery. Our implementation can mirror that shape with our
own original timings.

## 2. Projectile vocabulary

`ConfigEnums.ParticleArrowType` `[C# declaration]` (18 values) and the exported
`models/Arrows.glb` root's **18 children `[asset hierarchy]` — a 1:1 match**:

`Default_Ball`, `Default_Wave`, `Poison_Ball`, `Poison_Wave`, `Frost_Ball`, `Frost_Wave`,
`Fire_Ball`, `Fire_Wave`, `Lightning_Ball`, `Lightning_Wave`, `Blood_Ball`, `Blood_Wave`,
`Summon_Ball`, `Bhaal_Ball`, `Vlada_Ball`, `GreenAltarBall`, `RedAltarBall`, `RogueDaggerBall`.

- Every core element ships **both a Ball and a Wave form** — two flight silhouettes per
  element (lobbed orb vs travelling wave), chosen per attack rather than per element alone.
- `CardOrderEffectsType` = `Default | Overhead` `[C# declaration]` — the overhead arc is an
  explicit ordering/flight variant (matches `EffectArrow(..., overhead)`).
- The GLB contains **no meshes/materials/animations** — only names; the visual content of
  each arrow is not recoverable from the export.

## 3. Impact and status visuals on the struck card

`ConfigEnums.CardParticleEffectsType` `[C# declaration]` (44 values) maps to
`models/CardFX.glb` whose root has **59 children `[asset hierarchy]`** — same vocabulary plus
persistent/support entries. Element damage impacts:

- `Default_Damage`, `Poison_Damage`, `Frost_Damage`, `Fire_Damage`, `Lightning_Damage`,
  `Blood_Damage` — **one impact effect per element**, so a fire strike's impact differs from
  a frost strike's.
- Lifecycle set: `Boost`, `Deboost`, `Heal`, `Cast`, `Death`, `Death_Boss`, `Revive`,
  `Grave`, `Summoning`, `Transform`, `Spell_Use`, `Devine_Shield_Destroy`, `Support_*`.
- A parallel `_Square` family (`Fire_Damage_Square`, …) — a second size/format variant of
  the same effects (research doc: square-named variants are a taxonomy, not proof of use).

`ConfigEnums.CardCanvasEffectsType` `[C# declaration]` — persistent overlays drawn on a card:
`Devine_Shield`, `Boss_Shield`, **`Target`** (the target marker), `Boost_Glow`,
`Deboost_Glow`, `Stealth`, `Enrage_Square`, `Madness`, `Fungus`, `HunterMark`.

`models/BattleCardBaseUI.glb` `[asset hierarchy]` (154 nodes) — per-card overlay nodes:
`CardLightGold`, `Glow`, `CardEffect`, `AbilityBoostGlow`, `AbilityDeboostGlow`, `Particles`,
`Shield`, `ShineEffect`.

`models/BattleWindow.glb` `[asset hierarchy]` (196 nodes) — window-level layers named
`Effects`, `Arrows`, `FrontEffects`, `FrontArrows`, `DamageEffects`, `Light`, `Light_FX`,
`HighlightFrame`, `Arrow` — i.e. front/back effect and arrow layers plus a dedicated damage
layer and a highlight frame. Layout/z-order cannot be concluded from names alone.

## 4. Status on a card, and how the duration is shown reducing

`unity-scripts/BlackDeck.UI/BlackDeck/UI/BattleCardUIFX.cs` + `IBattleCardUIFX.cs`
`[C# declaration]` — the complete status presentation API of the reference:

| Method | Meaning |
|---|---|
| `SetStatusEffect(AbilityType type)` | Attach the status overlay for a type (`AbilityType.Fire/Frost/Lightning/Poison/...`). |
| `SetDeadStatusEffect()` | Death presentation (paired with `UIDissolve` on the same component). |
| `SetEffectValue(float value)` | Show the status's current magnitude/value. |
| `StatusEffectUpdate(float location, float speed = 0.5)` | Animate the overlay by a `location` parameter with default `speed = 0.5` — a **sweep/progress animation** across the card. |
| `StatusEffectStop()` / `StatusEffectReset()` | Stop the sweep; clear the overlay entirely. |
| **`SetEffectTurns(int value)`** | **Write the remaining turn count onto the card's status overlay.** |
| `Deflect(BattleCardUIDeflectEffectType)` / `StartDaggerSwing` / `StopDaggerSwing` | Deflection and dagger-swing motions. |

The component holds an `Image _cardEffectImage`, a `UIDissolve _cardEffectUI` (Coffee
UIEffect dissolve shader) and a `Tween _effectTween` `[C# declaration]`.

**Reading:** each turn the logic re-calls `SetEffectTurns(remaining)`; the count on the card
is decremented presentation-side, the overlay sweeps (`StatusEffectUpdate`) while active and
is cleared with `StatusEffectReset`/dissolve when the duration ends. `BattleCardUIFields`
also declares **phase-out counters** `[C# declaration]` (per-turn countdown components).
No numeric duration or tick order was recovered.

`ConfigEnums.AbilityType` `[C# declaration]` includes the four battle statuses we model:
`Fire = 4`, `Frost = 5`, `Lightning = 6`, `Poison = 7` (+ `Shield`, `Stealth`, `Buff`,
`Debuff`, `Heal`, …).

## 5. Damage feedback bubbles

- `models/CardDamageEffectsUI.glb` `[asset hierarchy]` (12 nodes): **`DamageBubble`,
  `CriticalDamageBubble`, `ReducedDamageBubble`** — three bubble flavours.
- `BattleCardUIDamageEffectType` `[C# declaration]`: `None, Normal = 1, Critical = 2,
  Reduced = 3` — matches the three bubble names (a guarded/reduced hit reads differently
  from a critical one).
- `BattleCardUIDamageEffect` `[C# declaration]`: a `TMP_Text`, `CanvasGroup`,
  `_tweenScale`, `_tweenAlpha`, `_defaultScale`, `_targetRect` and a callback — floats are
  **scale-tweened and alpha-tweened text anchored to a target rect**.

## 6. Audio and textures (names only)

- Element battle cues exist as files `[asset metadata]`: `Fire.wav`, `Frost.wav`,
  `Lightning.wav`, `Poison.wav`, plus `MeleeAttack.wav`, `RangeAttack.wav`, `Damage.wav`,
  `ShieldDestroy.wav`, `Buff.wav` (conditional length estimates in
  `BATTLE_PRESENTATION_VFX_MOTION_AUDIO_PLAN.md` §5; nothing was listened to; the exported
  RIFFs have zero-length headers — **not usable as-is**).
- Eight inspected static textures `[research doc]`: fire/lava ring, cyan frost crystals,
  mottled green poison bubbles, magenta/white branched lightning, **gold hexagonal honeycomb
  shield**, pale light glow, soft radial inner light, silver arrow on purple lightning.

## 7. Explicit non-conclusions

- No timing/easing values: all config getters are declarations only; `BattleWindowAnimation`
  bodies are empty stubs.
- GLB exports contain no meshes, materials or clips — hierarchy names are an inventory, not
  a rendering or a motion.
- Which event selects which `ParticleArrowType`, whether ball/wave maps to a rule or a
  skin, and how `overhead` is decided: unknown.
- Status tick order, stacking and whether `SetEffectTurns` is called before or after the
  rule decrements: unknown (bodies empty).

## 8. Deck of Doom pass-8 mapping `[project proposal]`

Original implementation, navy+gold assets, presentation-only off `fx_events`, reduced-motion
gated, no rules change:

| Reference shape | Our pass-8 implementation |
|---|---|
| `BaseAttack` forward/back speeds+easings, `AttackScale` | Melee **lunge**: attacker card travels ~120 px toward the defender with ease-out forward / ease-in back and a 1.08 scale pulse; hit moment at ~40 % of the envelope. |
| `onCompleteHit` vs `onCompleteFull` | Impact FX (spark, tint, shake, number) are **future-stamped** on the event's `fx_spawn` clock so they land at the hit moment; recovery completes after. |
| `ScaleShakeAnimation` + `ShakePowerTarget/ShakeVibrateTarget` | Struck card: decaying sine shake (0.35 s) + 1.06 scale pulse. |
| `ShakeUI` | Existing per-strike screen shake retained. |
| `RangedAttack` + `ParticleArrowType` ball/wave | Element-specific flights: fire/lightning = **Ball** (lobbed, fire spins), frost/poison = **Wave** (flat, no spin); lightning is fastest, poison slowest; each has its own original sprite (`proj-*.png`). |
| `EffectArrow(..., overhead)` | Peak height encodes the arc; overhead stays above card art. |
| `CardParticleEffectsType {Element}_Damage` | Per-element impact burst strip on the struck card + element-tint flash on the card art. |
| `CardCanvasEffectsType.Target` | Pulsing target frame on the defender while the strike resolves. |
| `SetStatusEffect` + element wash | Status adds a translucent element wash + element edge glow over the card art (icons with counts already exist). |
| **`SetEffectTurns`** | Turn count already drawn per icon; on each per-turn decrement the icon **ticks**: white flash + count pop (`decay` events). |
| `StatusEffectUpdate` sweep (`speed = 0.5`) | Sweep-in when a status attaches (glow sweep over ~0.5 s); wash **dissolves out** over 0.5 s when the count reaches 0. |
| `SetDeadStatusEffect` / `UIDissolve` | Existing frame dissolve retained (pass 7). |
| `BattleCardUIDamageEffect` scale+alpha tween | Floaters pop (1.5→1.0 scale) then rise and fade. |
| `ReducedDamageBubble` (`Reduced = 3`) | Guarded strikes float as a teal `−N GUARDED` bubble (`meta.reduced`). |
| Reduced-motion policy `[research doc]` | No lunge travel/shake/tint pulse/sweep; projectile skips to impact; wash and counts remain as static state. |
