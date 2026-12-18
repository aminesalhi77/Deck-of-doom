# Visual interface, motion and asset research

## Scope and evidence

Source: the reference repository at commit `16d344fad82b741779e8fe5505907d87e524aaca`, examined read-only. The user has now explicitly asked to include visual assets, VFX, motion and 3D models alongside continuing code study. This is an initial broad pass, **not** a complete visual or gameplay reconstruction.

Evidence types:

1. **Exported node hierarchy:** names and parent/child relationships in selected `models/*.glb`; see `SELECTED_UI_GLB_HIERARCHIES.md`. It does not faithfully establish original screen positions, anchors, rendered appearance, execution or animation timing.
2. **UI C# declarations:** fields and method signatures in the eight files named below. The top-level exported method bodies are empty/default-return stubs, so behavior must not be inferred from them alone.
3. **Provided visual concepts:** the eight images in the project's `reference/` directory. Their filenames and repository README identify them as generated/user-provided concepts, **not verified screenshots of the running Black Deck game**. They express a visual target but cannot verify Black Deck rules or layout.
4. **Asset metadata:** `reference-asset-metadata.tsv` inventories 1,742 entries by path, byte length, SHA-256 and basic format metadata. Filename classifications and file existence do not prove usage, licenses or display order. No source images or 3D assets were added to the game.

No game was run and no audio was listened to. Three non-portrait images were viewed briefly as samples: `StartScreenBack_3_3.png` appears as a thin pale image strip; `clouds.png` is a pale cloud-like image; `button active.png` is a tiny dark square. Those individual samples do not establish full compositing or screen appearance. Temporary inspection copies were removed. Original Black Deck art, characters, logos, audio and asset shapes must not be reused as Deck of Doom deliverables.

## A. Hub and navigation

### Observations

- `models/MainMenuWindows.glb` has 868 exported nodes. Its `Background` subtree includes named image layers, clouds, birds, smoke, fire, ship, water, vignette, light and snow. Names demonstrate separate scene elements, not their visibility or animation.
- The same hierarchy includes world-action groups named `ButtonsAdventure` and `ButtonsMerchants`, actions such as campaign/dungeons/arena and town/forge/market, a `SafeArea`, a `Top` region with a multi-resource bar, plus a `Bottom` subtree and deck-related button nodes. Many mode-specific bars exist in the export; not all are necessarily visible at once.
- `MainMenuWindowButtons.cs` declares separate active/disabled sprite lists, icons, locks, alert indicators, labels and state-update methods for world actions. Its stubs do not show exact behavior or placement.
- `MainMenuWindowAnim.cs` declares bird positions and cached bird objects, separate canvas groups, logo dissolve, campaign tween and load/skip/reset methods. `CloudsController.cs` declares cloud speed/delay/scale ranges, move lines, a prewarm method, tweens and cancellation-aware animation. The declarations support independently designing layered environmental movement; they do not establish exact speed, opacity, random distribution or direction.
- The two user-supplied hub concept images show a persistent top resource strip, bottom navigation and a dark screen with large grouped activity destinations. They are portrait concepts, not approved PC coordinates or actual reference screenshots. User direction now requires PC 1920×1080 first and a separately designed phone version.

### Deck of Doom direction

- Put primary navigation **along the bottom**, as explicitly requested, not a left navigation rail. Reserve the upper strip for a concise selection of relevant player/progress resources; avoid crowding every possible resource on screen.
- Keep the environment dominant and navigable. Use independently created foreground/midground/background elements with slow cloud/fog drift, restrained embers, and occasional localized light. Separate the two pre-existing 720×1280 world backgrounds rather than merging them into a panorama. The screen may transition or pan between them, but that transition is a project design choice.
- Give each destination clear hover, keyboard focus, pressed, locked and notification states. Never rely on color/glow alone. Use original iconography, frames, lettering and composition, not copied art. Make reduced motion stop decorative movement and replace large screen transitions with short fades or immediate state changes.
- **Current project mismatch:** `scripts/desktop.gd` declares and draws a left `RAIL_ITEMS` navigation and preloads portrait textures. That conflicts with the user's current bottom-navigation and no-unit/hero-portraits directions. This research pass does not alter the UI; redesign and verify it before calling the result compliant. Existing portrait resources need not be deleted, but should not be displayed during the current pass.

## B. Battle composition and readability

### Observations

- `models/BattleWindow.glb`: 196 nodes, including enemy and ally card-position groups, each with six named slots including one `Pos_1_Leader`, deck counts, text bar and leave/autoplay/speed controls. These are placeholder nodes in this export, not proof of the number of live cards, deployment rules, precise arrangement or dimensions.
- Its `BattleCanvas` includes `Cards`, `Effects`, `Arrows`, front-card/front-effect/front-arrow groups and damage-effects nodes. This points to deliberate visual layering, but not exact draw order in the running game.
- `BattleCardBaseUI.glb`: 154 nodes including rarity color/glow groups, an HP/Strength text area, attack-pattern icon, five named ability-icon elements, shield, phase-out counter, card effect mask and evasion/block/parry labels. These names establish authored presentation elements only; five icons are not proof of a five-ability gameplay cap.
- `CardDamageEffectsUI.glb` contains separate critical, normal and reduced-damage bubble groups. This does not establish formula or actual timing.
- A separate `GodsBattleWindow.glb` uses groups including altar-labelled positions and HP bars; special-mode layout must not be generalized into the normal battle rule set.
- The user-supplied battle concept depicts opposing card groups, health/Strength markers, attacks, status labels and bottom navigation in portrait form. Its numbers, art, card counts and turn labels are not verified game rules; desktop should be purpose-designed rather than stretched from this concept.

### Deck of Doom direction

- Preserve an uncluttered central battlefield with visually distinct ally/enemy zones, immediately readable active turn, current Strength, clear selectable targets and visible action feedback. Put controls in a consistent peripheral region without covering targets.
- Draw background, status/cell markers, cards/empty portrait placeholders, effects, floating results and overlays in separately managed layers. Placeholders must remain intentional, not broken-image icons. Do not display hero/unit portraits during the current improvement pass.
- The current `scripts/battle.gd` implements one active front card per team with replacement, not the multi-position interactions suggested by the reference hierarchy. Treat that as an implementation gap, not evidence that any exact multi-position rules are already known.
- Never let large VFX obscure the current target, control labels or critical outcome. Offer a reduced-motion option and preserve a text/event history. Tie visual cues to battle events while simulation remains deterministic and independent of animation callbacks.

## C. Card, deck, campaign, equipment and reward screens

- `DeckBuilderWindow.glb` has 4,168 nodes, including deck tabs/panel, deck power, slots named `Slot` through `Slot (8)`, unit/hero tabs, filtering and sorting controls, plus scroll areas. These nine labels are scene nodes; they are **not** independent proof of the currently planned 1+8 deck rules or how the layout adapts.
- `MapWindow.glb` has 392 nodes, including campaign/dungeon map scroll groups, directional controls, milestones and back/home actions. Named scroll groups do not prove scrolling direction or unlock rules.
- `ArtifactsWindow.glb` has 1,158 nodes, including nine named item slots, simple/accessory tabs, auto-equip/undo, filtering, selection/sell, equip/unequip and upgrade controls. Their presence does not prove when a slot unlocks, equipment prices, slot composition or which actions are available by default.
- `CampaignVictoryDefeatWindow.glb` has 414 nodes including victory/defeat groups, FX, stars, deck, reward/no-reward elements and continuation/replay-related controls. Runtime transitions, reward conditions and exact animation are unknown.
- `DungeonHubWindow.glb` has 322 nodes, with a scroll area, dungeon panel, background image, resource/timer/disabled state and navigation. The concept image shows illustrated rows and clear entry buttons; that visual reference is not evidence of current reference-game layout.
- **Our PC design:** use a strong header, focused content region, readable sort/filter controls and bottom navigation. Make keyboard focus, scroll clipping, hover and empty/error states first-class. Use distinct visual hierarchy for equipped, selected, locked and unavailable states. Avoid shrinking the portrait mockup into a tiny column.

## D. Animation and VFX — declarations versus verified motion

| Source | Declared hooks | Not established |
| --- | --- | --- |
| `BattleWindowAnimation.cs` | Card move, melee/ranged attacks, projectiles, scale/shake, hit/full callbacks, reset. | Actual movement paths, durations, easing, projectile sprites, hit timing or speed behavior. |
| `BattleWindowFX.cs` | Per-card damage bubbles, particle/canvas/animation effects, front/background choice and order. | Which effect appears for each rule, stacking, lifetime or visual palette. |
| `BattleCardUIFX.cs` | Status effect, dissolve-like component, deflect, effect turns and dagger-swing hooks. | Exact status visuals, shader settings, timing or rules. |
| `BattleCardUILogic.cs` | Info/shield/fade/highlight tween fields; HP, pattern, abilities and state changes. | Values, transition behavior, accessibility or gameplay meaning. |
| `CloudElement.cs`, `CloudsController.cs` | Cloud canvas group, randomized range fields, prewarm, tweens and cleanup hooks. | Real speed, spawn rate, opacity, layering or running appearance. |
| `MainMenuWindowAnim.cs` | Bird movement caches, logo/load canvas groups, campaign tween and skip hook. | Exact choreography, logo design, frequency or timing. |
| `MainMenuWindowButtons.cs` | State-specific backgrounds, locks, labels, alerts and actions. | Exact layout, interaction callbacks or visibility conditions. |

**Our original motion specification:** prioritize responsive input feedback, then single-action combat readability, then ambient mood. Use a small number of reusable effect families: melee impact, ranged projectile, heal, shield/block, damage-over-time and status application/removal. Each needs a stable color plus shape/text cue, bounded lifetime, predictable cleanup, a low-cost/reduced-motion version and a test for overlapping effects. Use GDScript to drive state; C/C++ is optional for performance-sensitive VFX, not required for ordinary UI.

## E. Asset and model inventory, limits and next steps

- Archive categories: 1,002 files under `images/`, 659 `.glb` under `models/`, 54 audio files and 27 font files. `images/meta-logo.png` starts with a JPEG signature despite its extension; the asset index flags this mismatch. Other image entries were parsed as PNG headers; this is technical metadata, not a full visual review.
- Of 659 GLBs, 41 contain at least one GLB mesh; no GLB contains an animation object in the exported JSON. This is a property of this export only, **not** proof the original game has no animations or that its assets are static. Some GLBs preserve UI node hierarchies without sprite renderers, Unity components or animation timelines. Four `Summon3dChipEnvironment_*` GLBs contain 14–15 meshes and embedded texture references; their usage and appearance remain to be studied. Many mesh-bearing files are named primitives or chip pieces.
- The audio metadata was inventoried by name/format, with WAV technical duration when parsable; OGG duration and sonic content were not verified. Font names/containers are listed, not their licensing, glyph coverage or suitability. Never reuse them without separately confirming rights.
- Next: inspect representative **non-portrait** original-reference visual samples by role (UI states, environmental layers, effect shapes and map art) without copying them into the game; investigate Unity sprite metadata, prefab components and shader/particle sources; examine actual audio cues separately; trace presentation code and animation data; compare against a Godot 4.7 running build. Track every conclusion by evidence source and keep design choices separate from reverse-engineered facts.
