# Deck of Doom

An original PC-first dark-fantasy card game in development. Open `project.godot` in **Godot 4.7** and press **F5**. The desktop design canvas is 1920 × 1080. The game is not yet complete: battle now shows a formation (front unit, reserve minis, hero chips, a live 3D arena band) but units do not move between lanes.

## Current playable loop

1. Use the **bottom navigation** or keys **1–6** to open World, Campaign, Deck, Summon, Market or Artifacts.
2. In Deck, choose exactly eight units; selection order determines their initial battle order. The hero is currently fixed.
3. In Campaign, use Previous/Next to browse six stages and choose an unlocked stage. Win to unlock the next stage and earn coins; keep at least six of your eight units alive for three stars (two for three to five), which pays up to +20 coins on the first clear. Cleared stages replay for a flat 20 and can improve your stored star rating.
4. In battle choose **Attack** (Space), **Guard** (G), **Swap** (S) or **Rally** (R). Swap opens a picker of your nearest reserves; picking one deploys it and the old front joins the reserves (a single reserve deploys immediately). Rally gives your front +3 Strength and then cools down for four of your turns. Guard halves the following enemy direct strike, rounded up. The enemy then takes its turn. Damage numbers, slash arcs and status words float over the struck side; the field shows hero chips, the front units, up to two reserve minis each and a 3D arena band. Open the history with **H** or the battle field guide with **F1**. Leaving an active battle requires retreat confirmation.
5. In Artifacts, equip or upgrade your owned relics with coins (the screen sits in a generated vault); the Market sells three additional relics once each (180/320/480 coins). A settled victory opens a results procession — stars slam in, coins count up — before you return to the campaign. The world's TOWN HALL (second page) holds your records behind a rotating 3D medallion and links to the war table, forge, quartermaster and rite.
6. In **Summon** (the Ashen Rite), spend coins on single (100) or ten (900) draws from a disclosed weighted pool. Ten-pulls guarantee a rare or better; duplicates refund 25 coins. The result commits and saves **before** the reveal animation starts, and the receipt history survives restart. Sealed cards in the Deck screen link here.
7. The rite plays a **portal cinematic**: an original GLB arch with a shader vortex surface inside a live 3D SubViewport, camera dolly, teal-to-gold phase light and rising rune motes during the 0.9 s channel; the commit then fires a shockwave and gold bloom while each card flies from the portal to its slot with a rarity light column (epic/legendary also burst). Screen transitions sweep gold-edged panels across the seam. None of it has been seen rendered.

The current balance values (prices, weights, strengths, rewards) are provisional original project choices, disclosed in-game and in `GAME_RULES.md`.

Strength currently acts as both attack damage and health. Melee attackers take simultaneous retaliation; ranged attackers do not. Fire, poison, frost and lightning have initial status rules documented in `GAME_RULES.md`. Defeated units are replaced automatically, and the hero is protected until units are exhausted.

Both interfaces share the living-world background: separate scene art with drifting mist and cloud layers, moonlight rays, and independently breathing local glows at each place marker, driven by the optional native atmosphere class with a static fallback. Reduced-motion mode freezes the mist and glows. As with everything visual here, this has been verified logically in headless tests but not seen rendered.

The current desktop displays **empty character frames**, not hero or unit portraits. The existing separate world backgrounds remain separate; bottom navigation, fog and the initial effect have not yet been visually approved in a real rendered Godot 4.7 session. Reduced-motion settings disable large motion and change the native attack effect to a stationary marker.

The desktop interface now runs on a generated **design kit** rather than flat boxes over illustration: nine-sliced ink-navy panels with gold hairline frames, gilt plates for the results overlay and the artifacts Relic Ledger, a screen vignette with drifting dust motes (frozen under reduced motion), gold ornament rules under section headers, woven card faces in portrait wells, radial light pools behind cards and showcases, a pulsing glow on the active navigation item, and a regenerated navy-and-gold button set. The arena and market backdrops were cross-wired and are corrected; the summon arch is restyled to dark stone; portrait-era concept textures with foreign labels are no longer drawn on PC. Screens are alive: backdrops breathe with a slow pan, two fog bands drift across the plate, the moonlight shaft sways, flank torch pools flicker and warm embers rise over every screen — the whole layer parks in a static pose under reduced motion. Everything is original or user-provided concept work — nothing from `game-ref` ships (see `GAME_RULES.md` §35–§38). Pass 7 adds the presentation FX layer: pooled bursts/coin flights/floating text/glows, elemental projectiles and card dissolves in battle, an opening reward chest and arena medal on results, an emissive portal-core and prize-chest GLB, four new canvas shaders (dissolve, sheen, shimmer, glow pulse) and two new C++ motion classes in the GDExtension — all generated by committed tools and frozen under reduced motion. Pass 8 deepens battle presentation from the reference study: melee cards lunge into their target with hit-moment impacts, ranged attacks fly element-specific ball/wave sprites, struck cards shake and tint under a pulsing target frame, and status effects wash the art, pop their per-turn countdown icon on every decay tick and dissolve out when they expire (GAME_RULES §38). Pass 9 studies `oil-ui`'s motion corpus and Black Deck RE's deck-builder declaration and rebuilds both around them: a big generated hero portrait panel with the Rally ability plate, a 4×2 battle-order lineup grid with reorder arrows, kind + attack filter rows underneath, a hero-first paginated collection strip with `LINEUP/SEALED` capacity, a directional gold-edged wipe whose backdrop travels with the swipe so screens feel connected, one sliding bottom-nav slab with icon pop, first-entry stagger and pointer tilt/gloss on cards, and a new C++ spring core (`DeckSpringMotion`) behind the slab and pan (GAME_RULES §39). Pass 10 rebuilds the trade and battle layer from the plan in `PASS10_PLAN.md`: deck cards scale on hover (details follow clicks only) with rarity beams travelling their frame via a new C++ `FrameBeam` core; the unified battle puts six field cards and three reserves per side on one arranged board, ours always left, HP-only with zero action buttons and melee trading pre-hit HP both ways; the summon rite becomes four sigil banners with visible per-banner pity counters paid in tokens; the Market sells token crates and equipment by rarity while the Shop runs a rotating free daily, a weekly bundle and supply crates (no cards anywhere); equipment carries rarity stars, named abilities and 2/3/4-piece set bonuses; the world-map summon circle is now a six-slot Sparring Pit with timed drills and manual level-ups; the Town Hall binds elemental factions for % Strength; card skills surface the element loop the battle already resolves; and a second native core (`OfferRng`, with **doctest** vendored under `thirdparty/doctest`) drives the daily-offer rotation (see `PASS10_REFERENCE_STUDY.md`).

## Save safety

Progress uses `user://deck_of_doom_save.json` in **version 4**, which adds the owned-unit collection, owned relics, lifetime summon count and the last 12 summon receipts. Version-3 saves load with the starter collection and upgrade automatically on the next write; versions newer than 4 still block writes. The game writes a temporary file beside the save and attempts to rename it over the previous file only after a successful write. If replacement fails, the previous file is retained and the UI reports failure; deck edits, equipment changes, upgrades, settings, and victory rewards are rolled back in memory. Invalid or newer-format saves are not overwritten, and the desktop shows a warning. Preserve the original save and restore a known-good copy manually if necessary. A victory whose save fails remains pending in the battle screen; retry saving or explicitly leave without the reward. This is not a full crash-recovery or concurrent-writer system, and it is not a guarantee against power loss.

## Native effects

Gameplay, battle rules, progression and interface behavior are GDScript. An original C++ impact effect is available through a Godot 4.7 GDExtension; the included binary targets **Linux x86-64**. See [`native/effects/README.md`](native/effects/README.md) for build instructions, fallback limitations and platform support. The pinned `thirdparty/godot-cpp` submodule is needed to rebuild it. `game-ref` is a separate optional reference submodule and is not needed to play; do not use its artwork as game assets. If you initialize it for study, create `game-ref/.gdignore` first so the editor skips the 939 MB archive (a `reference-research/.gdignore` is already committed for the same reason).

```sh
git submodule update --init thirdparty/godot-cpp
```

## Tests

After importing the project in Godot 4.7:

```sh
godot --headless --path . --script res://tests/campaign_flow_smoke.gd
godot --headless --path . --script res://tests/summon_transaction_smoke.gd
godot --headless --path . --script res://tests/shop_transaction_smoke.gd
godot --headless --path . --script res://tests/summon_ui_smoke.gd
godot --headless --path . --script res://tests/reward_transaction_smoke.gd
godot --headless --path . --script res://tests/save_integrity_smoke.gd
godot --headless --path . --script res://tests/native_effect_smoke.gd
godot --headless --path . --script res://tests/desktop_smoke.gd
godot --headless --path . --script res://tests/hub_smoke.gd
godot --headless --path . --script res://tests/battle_smoke.gd
godot --headless --path . --script res://tests/progression_smoke.gd
godot --headless --path . --script res://tests/arena_flow_smoke.gd
godot --headless --path . --script res://tests/sparring_smoke.gd
```

The campaign-flow smoke test follows one deterministic route using the starter deck, twelve opening-stage replays and two fully upgraded artifacts. It establishes that this route can clear the six stages, not that the economy or difficulty is well balanced.

The native-extension test requires a supported platform and the extension to load. Headless tests do not verify graphics, animation quality, audio, accessibility, balance or behavior on a real CachyOS desktop.

See [`DECK_OF_DOOM_ROADMAP.md`](DECK_OF_DOOM_ROADMAP.md), [`GAME_RULES.md`](GAME_RULES.md) and `reference-research/` for the production plan, project rules and research limitations.

On the desktop deck screen the hero portrait leads, the 4×2 grid holds your eight units in battle order (the ‹ › arrows on a card reorder it), the filter rows below switch `ALL/HEROES/UNITS` and `ALL/MELEE/RANGED`, and tapping a card in the collection strip adds or removes it — sealed cards open the Summon rite.
