# Part 6: battle presentation, motion, lighting and audio

Reference: `black_deck_re` revision `16d344fad82b741779e8fe5505907d87e524aaca`. This is a source/asset study and a proposal for original Deck of Doom presentation. It is **not** a recreation of verified in-game animation timing or sound design. `[C# declaration]` identifies an API/field; `[asset metadata]` identifies an exported hierarchy or file header; `[visual observation]` refers to a previously viewed static image; `[project design]` is our own proposal. Many exported C# bodies are stubs. No reference animation was played, no audio was listened to, and no Godot 4.7 visual test was run in this pass.

The user's next requested research area is **interface arrangements, motion and links between screens**; section 10 defines that next pass but does not claim it is complete here.

## 1. What makes presentation different from mechanics?

Battle logic decides what happened; presentation communicates it. A reference method named `onCompleteHit` is evidence of a callback boundary, not proof that it applies damage, determines targeting or owns the state. Likewise, a particle named `Fire_Damage` is a visual label, not proof of fire damage magnitude or status duration.

In our game, make gameplay authoritative in GDScript and presentation a consumer of committed, ordered events. This is a **project architecture choice**, not a verified claim about how the reference handles animation callbacks. Original visual and sound assets are required; do not reuse reference art/audio.

## 2. Reference C# presentation layers

### 2.1 Window-level effects

`unity-scripts/BlackDeck/BlackDeck/IBattleWindowFX.cs` declares:

- damage bubbles, with a numeric value and damage-effect type;
- particle, canvas and animation effect overloads, including an `isFrontFx` argument on the particle overload;
- effect stop and per-card state APIs.

`unity-scripts/BlackDeck.UI/BlackDeck/UI/BattleWindowFX.cs` declares maps from battle-card UI to `CardDamageEffectsUI` and `CardEffectsUI`, and an order update operation. It implies per-card effect lookup and front/order concepts. Empty method bodies prevent us from reconstructing pooling policy, z-order, allocation, exact timing or when effects are invoked.

### 2.2 Card-level overlays and status feedback

`BattleCardUIFields.cs` in the same UI directory declares a light-border image/rect/canvas, shield canvas, HP bar, abilities icon array, effect label, phase-out counters and deflect/dagger-related components. `BattleCardUIFX.cs` declares a card effect image, a `UIDissolve` field and status update/reset/turn-counter methods. The code confirms components and hooks; it does **not** reveal the dissolve shader, actual motion, colors, animation duration or the meaning of specific status mechanics.

`BattleCardUIDamageEffect.cs` declares a text field plus scale/alpha tweens and a target; `BattleCardUIDeflectEffect.cs` declares movement/alpha tweens. These are presentations of numeric/deflection-related feedback, but their text, speed, trajectories and current runtime state are not recoverable from stubbed bodies.

### 2.3 Animation and motion controls

`unity-scripts/BlackDeck/BlackDeck/IBattleWindowAnimation.cs` declares melee/base and ranged attacks, separate hit/full callbacks, projectile paths, card scale, target/UI shake and movement-to-position. `IConfigFightAnimationData.cs` has separate forward/back speed/scale/easing fields, ranged parameters, target shake and guild-boss UI-shake fields. The exported C# data gives **parameter names**, not the real configured values, event ordering or frame timing.

`unity-scripts/BlackDeck.UI/BlackDeck/UI/CardEffectsUI.cs` declares particle/canvas/animation dictionaries, follow-target functions and pool lifecycle hooks. `ParticlePlay.cs` names play/stop, speed multiplier and disable/destroy/cancellation-related operations. `BattleAnimationEffect.cs` declares an animator and completion callbacks. These support a lifecycle-oriented presentation architecture but do not prove actual pooling sizes, pause handling, playback guarantees or shader details.

## 3. Model hierarchy inspection: concrete findings

Read the GLB JSON for six specific models. Their exported files have **zero GLB animations, meshes and materials**; that limits this observation to node hierarchy and included transforms. It does not mean the original Unity game lacked animation, sprites, effects or materials—the exporter may not preserve them.

| Reference file | Exported nodes | Selected named nodes | What we cannot conclude |
|---|---:|---|---|
| `models/BattleWindow.glb` | 196 | `Effects`, `Arrows`, `FrontEffects`, `FrontArrows`, `DamageEffects`, multiple `Light_FX`/`Light` names | Actual z-order, appearance, position in the runtime UI or animation. |
| `models/BattleCardBaseUI.glb` | 154 | `CardLightGold`, `Glow`, `CardEffect`, `AbilityBoostGlow`, `AbilityDeboostGlow`, `Particles`, `Shield`, `ShineEffect` | Which rarity/status shows each node or whether they move. |
| `models/CardFX.glb` | 187 | Root `CardFX` has 59 children; named entries include shield, heal, boost, elemental damage and square variants | That every named effect is active or what its particle systems look like. |
| `models/CardDamageEffectsUI.glb` | 12 | `CriticalDamageBubble`, `DamageBubble`, `ReducedDamageBubble` | Their exact numbers, typography, color, animation or combat calculations. |
| `models/Arrows.glb` | 73 | Root `Arrows` has 18 children; names include `Fire_Ball`, `Frost_Wave`, `Lightning_Ball`, `Poison_Wave` | Exact projectile paths, speed, targets or which gameplay event selects them. |
| `models/SummoningGatesWindow.glb` | 35 | `SummonGateFX`, `StaticFX`, `SpawnFX`, `Center_lightrays`, `ExplosionFX` | That these play in a particular order or match a specific banner. |

Source model hierarchy is a useful **inventory of visual components**, not screenshot evidence or reconstructed motion. Many position nodes lack explicit transforms in the GLB export; avoid designing an exact layout from node names.

## 4. Static visual references already inspected

The preceding `ABILITIES_EQUIPMENT_AND_VFX_DEEP_DIVE.md` records eight separately inspected static images: fire/lava, frost/crystals, poison/green bubbles, purple lightning, gold hexagonal shield, two pale light textures and a lightning-arrow illustration. These show possible visual motifs and color separation, **not** alpha blending, animation timing, actual shader effects or mechanical values. Card portraits inspected earlier include creatures, constructs, humans and unusual entities; portrait art must not be used in the current pass.

For Deck of Doom, choose an original visual vocabulary: readable silhouettes, controlled light and strong distinction between beneficial/negative/status/damage effects. Do not copy Black Deck's individual graphics, portrait compositions or sound files.

## 5. Audio file inspection and a decoding limitation

`[asset metadata]` The export contains 54 audio files: 41 start with RIFF and 13 with OggS. The extension alone was not taken as proof of usability. Eleven named battle/summon RIFF files (`MeleeAttack.wav`, `RangeAttack.wav`, `Damage.wav`, `Fire.wav`, `Frost.wav`, `Lightning.wav`, `Poison.wav`, `ShieldDestroy.wav`, `Buff.wav`, `CardResurrection.wav`, `SummonGatesStart.wav`) declare PCM, mono, 44.1 kHz and 16-bit in their apparent headers, but the RIFF and data chunk lengths in these exported files are zero. Python's standard `wave` parser rejected the original bytes as not a WAVE file.

For **metadata-only investigation**, lengths were temporarily patched in memory to the total remaining bytes, allowing `wave` to interpret them. Under the explicit assumption that all bytes after the 44-byte header are PCM, the derived durations are approximately:

| File | Approx. seconds from patched in-memory header |
|---|---:|
| MeleeAttack | 1.50 |
| RangeAttack | 1.20 |
| Damage | 1.80 |
| Fire | 1.38 |
| Frost | 2.40 |
| Lightning | 3.00 |
| Poison | 2.40 |
| ShieldDestroy | 1.50 |
| Buff | 2.40 |
| CardResurrection | 2.40 |
| SummonGatesStart | 5.75 |

These are **conditional file-length estimates**, not verified sound duration, audible contents, onset timing or how long the game plays them. Original archive files were not edited, imported or listened to. Determine real compatibility and playback by inspecting the export safely or using a proper decoder later; do not base our effect timing on these estimates.

## 6. Mapping cues to an original event-driven presentation

The table is a **Deck of Doom proposal**, not reconstructed reference behavior. Each visual cue consumes a committed event with stable `event_id`, actor/target IDs and data; it never changes stats. In the current pass cards use empty frames/no hero or unit portraits.

| Project event | Visual communication | Optional original sound | Legibility/fallback |
|---|---|---|---|
| Turn/actor ready | restrained border emphasis and clear active-team label | soft attention cue | text/icon plus focus outline; static when reduced motion. |
| Action declared | actor lifts/highlights briefly; target outline | short movement cue | no screen shake required; visible target indicator. |
| Projectile launched | line/particle travels from actor anchor to target anchor | whoosh | non-color shape and direction; skip to impact in reduced motion. |
| Damage applied | localized impact, numeric delta and bar change | impact cue | readable number with sign and optional combat log; no flicker required. |
| Shield gained/broken | bounded outline plus shield value/icon; break effect on removal | shield cue | persistent icon/label, not glow alone. |
| Heal | upward value and brief supportive accent | heal cue | `+` value/text/icon; no color-only meaning. |
| Status added/ticked/removed | distinct icon, label and turns where the rule supports it | subdued status cue | hover/keyboard accessible description; no invented status duration. |
| Card removed/replaced | fade/slide to zone and new frame enters | fall/deal cue | instant swap available; updates model once. |
| Battle end | outcome panel and committed reward information | victory/defeat cue | readable and skippable; no repeat grant on animation callback. |

A real event schema, IDs, order and playback logic must be implemented and tested; this is a plan, not existing functionality. Exactly how combat outcomes and values are calculated belongs to the battle rules and remains separately researched.

## 7. Original Godot presentation architecture

### 7.1 Scene/layer responsibilities

- `BattleView` owns positioning and input presentation, not combat calculations. It obtains logical slot IDs from battle state and translates them to visual anchors.
- `CardView` shows an empty portrait frame, name, role, current/max values, selection/focus state and status indicators. It should support characters of any species without assuming a humanoid silhouette.
- `EventPlayback` sequences or skips committed presentation events and tracks a playback generation/cancellation token. It should never call `apply_damage`, grant a reward, or roll battle RNG.
- Independent layers can render ambient background, card bodies, card status overlays, below/above-card particles, projectiles and floating numbers. Choose final order based on our own UI tests, not exported GLB names.
- `AudioDirector` maps project events to original audio cues with user-controlled master/music/effects levels, concurrency limits and safe cancellation. If sound files are unavailable, gameplay remains usable.
- Reusable FX nodes should be reset before reuse and released on scene exit. Pool limits, particle count and concurrent sound limits must be measured on target hardware rather than invented as reference specifications.

GDScript owns game logic. Godot canvas shaders/GPU particles or optional C/C++ effects may be used when helpful and maintainable; do not revive rejected native UI. Work toward Godot 4.7 and validate on the actual target version.

### 7.2 Timing policy and reduced motion

Exact reference timings are unavailable. For our game, author timings as a versioned, tweakable presentation profile rather than hard-coding mechanics to delays. Design short windup/impact/recovery envelopes; user settings can scale or replace them with static states. Do not equate a sound file's total length to an animation duration.

- **Full:** modest motion with localized effects, clear visual hierarchy and legible text.
- **Reduced motion:** remove camera shake and large travel; show static or short fades while preserving all text/status information.
- **Reduced flashing:** clamp contrast and frequency; avoid repeated full-screen flashes and use cues other than color.
- **Fast/skip:** advance presentation only; simulation state, event order, reward grants and RNG draws remain the same. Ensure users can review the combat log.

### 7.3 Event ordering and cancellation example

For an original ranged action, the simulation might output `action_declared`, `projectile_cue`, `damage_applied` and `card_defeated`. A view can animate the first two, show the third at its presentation impact point and then remove the frame. This is a **design example**: the reference ordering is not established. If the player skips or the scene closes, cancel presentation tweens, set the view to the already committed state, and never re-dispatch events to gameplay. Give each battle/scene generation an identity so old callbacks cannot affect a new scene.

## 8. Current project: factual baseline

- `project.godot` points to `scenes/desktop.tscn`, a 1920×1080 design canvas using GL Compatibility, and declares Godot `4.7` in its feature marker. The app icon and boot splash are custom project assets; the desktop scene is a single scripted `Control` with custom drawing rather than a stock Godot menu/theme. This metadata does not certify a rendered result or target-platform compatibility.
- `scripts/desktop.gd` extends `hub.gd`, has its own per-frame transition fade (`transition_duration = 0.32`), original portrait wells, navy/gold panels, VFX, and a five-item bottom navigation. The current PC screen does **not** use the old left rail described in earlier research. Original portraits are present in code; this conflicts with the older empty-frame clause in `DECK_OF_DOOM_ROADMAP.md`, and that direction has not been changed by this implementation.
- `scripts/hub.gd` remains a separate compact/phone-style path with `queue_redraw`, `world_offset` interpolation, an `attack_flash`, card frames, original UI icons and its own bottom navigation. The main desktop scene uses the desktop's own drawing and input path.
- `assets/effects/` contains existing project assets `ember.png`, `mist.png` and two water masks. File presence does not establish that each is currently used, that the animations are polished, or that the user accepted the current appearance. Preserve the two separate world-background files; do not merge them.

## 9. Implementation and validation plan for our game

1. The PC bottom navigation is already implemented; do not repeat the old left-rail replacement. Reconcile the older no-portrait target with the active original portraits through an explicit project decision, without changing art policy in this presentation-only pass. Keep the approved battle concept as a reference, not a claim of current acceptance.
2. `battle.gd` already emits sequence-stamped presentation events with side/kind/amount/element and optional slot metadata. If the event contract is expanded, add stable actor/target identities and scene-generation cancellation while preserving one committed state change when playback is skipped or restarted.
3. Original attack/status cues and number feedback already exist; this pass adds desktop `heal`, `evade` and `summon` cues. The focused smoke test checks one-shot display, slot anchors, reduced-motion text and unchanged battle fields/RNG/history, but remains unrun in Godot. Extend it for paused, fast, skip and stale-callback paths if those playback modes are added.
4. Scene-scoped cancellation and pool reset remain open. Run failure/transition tests when the target card disappears, the scene changes, effects overlap, or a window closes.
5. Original music/SFX and settings already exist. No new support-event sound was added; continue testing import, mute, volume, concurrency and cancellation before adding any new cue. Never import reference audio just because it was found.
6. Profile 1920×1080 with multiple simultaneous cards, overlapping effects and low-spec targets. Verify text contrast, input focus and access to combat history. Adapt to phone only after the PC layout is working.

### Current implementation status (2026-12-15)

- `battle.gd` emits capped, sequence-stamped dictionaries (`seq`, `side`, `kind`, `amount`, `element`, optional `data`); this is the project's current event contract, not the richer stable-ID/actor/target schema proposed above.
- Desktop playback already handles damage, projectiles, melee lunge, status/decay/break, falls and sequence reuse. This follow-up added the missing desktop `heal`, `evade` and `summon` cues using existing original green/steel/violet light pools, ring pings, small arrow/star bursts and readable floating text. The phone hub already had support-event text/bursts.
- Full/reduced-motion coverage is added in `tests/battle_presentation_smoke.gd`; reduced motion keeps the label but creates no travelling ring, burst or temporary glow. The test also guards that these views do not mutate fields, history or RNG.
- This does **not** implement stable actor/target IDs, a cancellable playback generation, a standalone event queue, a sound cue for each support event, or actual renderer validation. The checklist below remains the acceptance bar for those outstanding pieces.

### Tests

- One simulation event causes at most one visible effect and no extra state change; repeated/stale callbacks are ignored.
- Full, reduced-motion, paused, fast and skipped playback produce identical final battle state, event order and RNG state.
- Exit mid-projectile, kill/replace a target, open a result panel and immediately restart: no leaked tweens, late audio or mutation of a new battle.
- Multiple events at once remain legible; shield/attack/status are distinguishable without color or sound. Combat log preserves information when VFX are disabled.
- Missing asset or unsupported GPU path degrades gracefully. Sound mute/volume and reduced-flashing settings persist correctly only after their storage is implemented/tested.
- Run automated checks on Godot **4.7**, plus real graphical/audio testing on target Linux/PC. Headless tests and metadata alone cannot verify visual quality or sound.

## 10. Next part: interface arrangements, motion and links

The next pass should inspect this as a navigation graph, not merely a list of windows:

1. **Inventory screens:** find root/hub, bottom navigation, collection/deck, character info, gear, summon, campaign, battle and result window declarations and exported hierarchies. Record exact filenames and distinguish absent layouts from stub code.
2. **Trace edges:** document concrete UI entry/exit, back/close and result flows when supported by callers/events; mark inferred edges and unavailable handlers. Include source/destination, state passed, prerequisites and side effects.
3. **Layout evidence:** identify anchors, grouped nodes, visual hierarchy and supported breakpoints only where the source/assets actually preserve them; exported GLB node names cannot prove pixel positions or transitions.
4. **Motion:** inspect transition types, panel animation, scrolling, hover/press/selection, fog and particle layers. Document actual observed motion separately from names/declarations and from our own proposed animation.
5. **Project blueprint:** create a PC-first bottom-navigation map, screen hierarchy, state ownership, back/escape behavior, transition cancellation and unsaved-action safeguards; verify keyboard/mouse and later phone adaptation. Keep no-portrait placeholders and original assets.
6. **Validation:** enumerate reachable/unimplemented routes, test back-stack/duplicate clicks and smoke-test the actual scene on Godot 4.7. Do not call a planned route implemented until it works.
