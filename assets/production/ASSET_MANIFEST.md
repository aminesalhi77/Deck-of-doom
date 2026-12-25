# Original production assets — initial batch

These are original project candidates, not Black Deck files and not approved final art. No hero/unit portraits are included. Asset generation preceded changes to gameplay/UI code in this batch. Review in a real running game before accepting.

| Asset | Intended role | Status and limitations |
|---|---|---|
| `navigation/button-idle.png` | A dark metal and brass surface behind a bottom-navigation label/icon | Generated individually; wide image on opaque black background, no alpha. It is a broad ornamental frame rather than a confirmed ready-to-use small button; needs sizing/cropping/nine-slice review and hover/pressed/disabled states. |
| `navigation/icon-deck.png` | Deck/collection navigation icon | Generated individually; dark card backs with brass detail on opaque black. Small-size readability, background removal and styling alongside other icons remain untested. |
| `environment/fog-overlay.png` | Atmospheric drifting fog layer over the world | Generated individually; black-background image suitable for exploration of screen/additive blending, not alpha. Seamless looping and reduced-motion variants are not verified; it must not obscure text. |
| `models/octagonal-pedestal-blockout.glb` | Possible environmental stage/pedestal | Original procedural geometry authored for this project: one octagonal mesh, 201 vertices, 104 triangles, basic dark-stone PBR material, no texture/animation. A deliberately simple blockout, not polished final 3D art. Actual visual quality, import, normals, scale and material need Godot 4.7 testing. |

The fog and UI assets are static images, not animated effects. Separate individual icons, button states, panels, models and audio still need production and in-context review. Do not assume that any generated asset is visually approved or already used by the game.

## Bottom-navigation icon candidates (second batch)

| Asset | Intended role | Status and limitations |
|---|---|---|
| `navigation/icon-world.png` | World route | Individual generated candidate; opaque black background, alpha and small-size readability unverified. |
| `navigation/icon-campaign.png` | Campaign route | Individual generated candidate; opaque black background, alpha and small-size readability unverified. |
| `navigation/icon-inventory.png` | Equipment/inventory route | Individual generated candidate; opaque black background, alpha and small-size readability unverified. |

These candidates are not yet integrated into the game. Existing project icons are temporarily used for the new bottom navigation to avoid dropping opaque black squares into the layout. The new fog image and GLB blockout are likewise not integrated or visually tested.

## Prepared navigation and fog assets

`navigation/ready/icon-{world,campaign,deck,inventory}.png` are 256×256 transparent derivatives of the individual candidates. Edge flood-fill was used on the three black-background images; the inventory candidate had a white rather than black background, so near-white was keyed instead. These automated masks may remove highlights or leave dark fringes; inspect and retouch at real UI scale. They are now referenced by desktop bottom navigation, but have not been evaluated in a running Godot renderer.

`environment/fog-overlay-alpha.png` is a resized alpha-masked derivative of the generated fog image and is now used over the hub world at low opacity, with slow crop drift in full motion and a stationary crop in reduced motion. This is not verified visually or for seamlessness. The original source candidates are retained. The button surface and GLB blockout remain unintegrated.

## Godot 4.7 import check

The local custom Godot 4.7 rendererless editor completed headless import of the image assets and `octagonal-pedestal-blockout.glb`. This checks an import path only, not appearance, normals, visual scale, color, transparency edges or runtime GPU compatibility. The same build has no system-font backend, renderer or audio, and is not a substitute for visual review.

## Living-world candidate batch

The original `assets/backgrounds/main-left.png` and `main-right.png` were retained unchanged. Static inspection showed a black stripe/smeared edge in the old left panel, and the old two landscapes are not demonstrably a continuous scene.

- `world/wilds-panel.png` and `world/settlement-no-moon.png` are two separately generated original landscape candidates. `settlement-panel.png` is the earlier source candidate that contained a second moon; the moon was removed in the edited candidate.
- `world/settlement-leading-fade.png` derives from the moonless image with alpha ramped across its left edge. It is drawn in a 120-pixel overlapping region with the wilds page; the original images are not merged. This is a visual blend of independently generated geography, **not a mathematically seamless matched panorama**. Inspect mid-swipe in a real renderer; rivers/mountains may not align and the join may need original art revision.
- `world/clouds-alpha.png` and `world/light-rays-alpha.png` are transparent derivatives of their individually generated black-background sources. Their corners test transparent, but soft edges and actual color need visual review. `world/light-glow-alpha.png` is an original procedural radial transparent mask, used for restrained warm light on settlement windows and reused as the radial texture for the Summon aperture's additive bloom.
- The desktop uses the candidate landscapes, cloud/ray overlays and localized glows. A native C++ effect supplies bounded drift/light modulation; reduced motion is stationary. No lightning strike, volumetric 3D lighting, animated water or real-time shadows are implemented in this pass.
- Godot 4.7 headless import and interaction/motion-state tests passed, but no rendered screenshot, animation, performance or user approval is available yet. Source overlays are retained separately for future refinement.

### Mid-swipe inspection

A temporary, static ImageMagick viewport reconstruction was used to inspect the two candidate crops and overlap. An initial diagnostic accidentally flattened transparency onto white; it was corrected and was never installed in the project. The corrected diagnostic had no white stripe, but the river and mountain geometry remain only an approximate match. This is **not** a Godot render, an animation review, or a merged panorama asset. The original separate images remain unchanged.

The hub also renders small drifting warm glows from the existing transparent radial light mask, with positions/opacity supplied by the C++ atmosphere extension. They disappear in reduced-motion mode. Their visual density and placement remain unreviewed in a real renderer.

### Water glints

The hub now places twenty small, soft blue highlights at manually selected river coordinates across the two candidate panels. The glints reuse `world/light-glow-alpha.png`; no new opaque background image is involved. Positions move with the associated panel and are clipped to its viewport. C++ controls their small drift and opacity; reduced-motion mode keeps them still. These are decorative highlights—not a flowing-water shader, physical reflections or a water simulation. Their alignment was checked on static diagnostic images with temporary colored markers; those markers are not game assets. The animation and exact alignment remain unverified in an actual renderer.

### Local lights and cloud depth

The hub uses the existing transparent radial light mask at nine image-space points selected from warm-lit window clusters in the two candidate backgrounds. A C++ curve gives each a different slow, bounded brightness; reduced motion is constant. A second faint cloud bank uses the same transparent cloud asset at a different motion phase. These are approximate decorative overlays, not physically emitted light or independently animated objects. Their visual alignment, intensity, readability and performance remain unverified in a renderer; no new images were generated in this pass.

## Deck / Summon / Market additions

| File | Purpose | Provenance and status |
|---|---|---|
| `summon/backgrounds/{verdant-uncommon,azure-rare,violet-epic,prismatic-legendary}.png` | Current integrated Summon world plates selected by each banner's authored featured rarity | Four owner-approved, text-free 1376 × 768 RGB plates. Each includes its own gateway; a source-space profile supplies the aperture crop and floor-reflection anchors. Lazy-loaded by the desktop; no separate gate asset is composited. |
| `summon/summon-chamber-source.png`, `summon/summon-chamber-{verdant,azure,violet,rainbow}.png` | Archived standalone chamber backgrounds | Earlier generated/cropped plates retained for provenance; not loaded by the current Summon path. |
| `summon/summon-circle-source.png`, `summon/summon-circle.png` | Archived standalone rune-circle asset | Retained for provenance; the current renderer animates the gateway already included in each rarity plate. |
| `deck/deck-table-v2-source.png` | Deck/Market slate tabletop backdrop | Second attempt after the first prompt produced a room scene (rejected, deleted); viewed once; unverified in-engine. |
| `shop/icon-{ember-idol,tide-charm,grave-bell}-source.png` and keyed `icon-*.png` | Market relic icons | Generated individually, keyed to alpha, viewed once; unverified in-engine. |
| `fx/fx-ring.png`, `fx/fx-spark.png`, `fx/light-shaft.png` | Summon VFX sprites | Procedural ImageMagick gradients with keyed soft edges (exact alpha intent, no AI fringe); unverified in-engine. |

The earlier 3D Summon gate and standalone 2D chamber/portal illustrations described below are retired experiments; their assets remain for provenance but are not loaded by the current game. The current desktop path draws one approved rarity plate, then uses a transparent 2D aperture shader to re-sample and gently animate that plate's built-in gateway. One tier-tinted additive radial bloom sprite reuses `world/light-glow-alpha.png` inside the existing aperture viewport; restrained light spill, floor reflections, three orbit sprites, and a bounded mote pool complement the plate. See `native/effects/README.md` for the active presentation contract. The original button faces remain for compact controls; ornate faces serve full-size desktop actions.

## Battle formation additions (pass 2)

| File | Use | Provenance / limits |
|---|---|---|
| `battle/battle-backdrop-source.png` | Battlefield backdrop (ruined causeway, teal moonlight, empty center for cards) | Generated individually; viewed once; not reviewed in-engine; drawn under a 30% dark veil and the 3D band. |
| `battle/icon-rally-source.png`, `battle/icon-rally.png` | RALLY hero-art button icon (tattered war banner) | Generated individually, keyed to alpha with 32% fuzz; viewed once; unverified in-engine. |
| `battle/fx-slash.png` | Slash arc over the struck side (first 0.4 s of damage events) | Procedural ImageMagick stroked arc with 5 px blur, black keyed to alpha; corner pixel verified transparent; unverified in-engine. |
| `models/octagonal-pedestal-blockout.glb` | 3D arena pedestal (normalized to 5 units by measured AABB, cylinder fallback) | Original primitive blockout authored for this project; framing unverified. |

The 3D arena rings/obelisks/ground/camera/lights are built at runtime from primitive meshes. Reduced motion parks the arena rotation and the floating numbers. No portraits were generated; fronts and minis keep empty frames.

## Archived standalone Summon portal illustrations (2D)

| File | Historical use | Provenance and status |
|---|---|---|
| `summon/portals/portal-{verdant,azure,violet,rainbow}.png` | Former separate doorway overlays for Uncommon, Rare, Epic and Legendary | Individually generated, edge-connected magenta matte processed to transparent RGBA by `tools/process_summon_portal_art.py`; 1024 × 1024. Retained for provenance only; not loaded by the current integrated-plate renderer. |

## Current integrated Summon presentation (2D)

`shaders/summon_aperture.gdshader` samples only the selected plate's source-space aperture crop, with bounded animated UV flow and restrained rarity-tinted washes. The active transparent SubViewport also contains a low-energy aura, one tier-tinted additive radial bloom sprite, three orbit sprites, and a capped mote pool. The bloom reuses `world/light-glow-alpha.png` with scale clamped to 2.0–2.9 and alpha to 0.06–0.16; it stays static with reduced motion, adds no separate doorway, and does not depend on HDR/post-process glow or a physical light. Reduced motion also parks the shader clock and leaves an informative static opening. The desktop adds subtle ambient haze and animated light/reflection streaks over the same scene. The gateway itself is always the one painted into the selected plate.

## Summon portal additions (pass 3; retired 3D experiment)

| File | Use | Provenance / limits |
|---|---|---|
| `models/summon-portal-arch.glb` | Retained portal-arch blockout from the superseded 3D experiment; not loaded by the current Summon runtime | Authored programmatically with trimesh (original blockout, not derived from reference art); kept for provenance. |
| `models/summon-portals/summon-portal-{verdant,azure,violet,rainbow}.glb` | Archived tier-specific 3D bases from the retired portal experiment; not loaded by current Summon | Original matte GLBs generated by `tools/gen_summon_portals.py`; see the adjacent archived-model README. |
| `fx/fx-shockwave.png` | Reveal shockwave ring (260→1760 px) and epic/legendary burst rings | Procedural ImageMagick stroked circle, blurred and black-keyed; viewed once; unverified in-engine. |
| `fx/fx-rune-mote.png` | Textured mote sprite used by the current integrated Summon aperture effects; also used by a retired 3D particle experiment | Procedural soft diamond, black-keyed; current normal/reduced composition has been captured in software, with explicit visual sign-off still pending. |
| `fx/fx-beam.png` | Rarity light columns over cards during fly-in (rare+ taller) | Procedural column × vertical gradient multiply, fuzz-keyed; viewed once; unverified in-engine. |
| `shaders/portal_vortex.gdshader` | Retained spatial vortex shader from the retired 3D Summon experiment; not loaded by the current 2D runtime | Hand-written additive polar-swirl/rune shader, retained as historical source only. |

The original 3D profiles selected ring arrangements, physical anchors, shader parameters, particles and lights; that design is historical and does not describe the current Summon viewport. Current tier profiles select the integrated plate, its source-space aperture/reflection anchors, rarity palette, and bounded sprite choreography. The retired GLBs and spatial shader remain provenance only. Reveal choreography values (0.45 s fly, 0.55 s shock, 0.9 s beam window) remain presentation-only and provisional.

## Results & Town Hall additions (pass 4)

| File | Use | Provenance / limits |
|---|---|---|
| `town/town-hall-source.png` | Town Hall page backdrop (great hall, empty center floor) | Generated individually from prompt; viewed once; not reviewed in-engine. |
| `vault/vault-backdrop-source.png` | Earlier niche-vault backdrop retained for Dungeons and Codex; artifact collection uses the dedicated archive backdrop below | Generated individually from prompt; still not reviewed in-engine. |
| `fx/fx-star-rays.png` | Rays burst behind stars during the results slam (also reusable) | Procedural ImageMagick radial lines, blurred and black-keyed; viewed once; unverified in-engine. |
| `models/records-medallion.glb` | Town trophy in a 430x250 SubViewport (star, inset, ring, stem, plinth; 6 meshes) | Authored programmatically with trimesh (extruded polygon + primitives); AABB-normalized at runtime; framing unverified. |

Town service icons reuse `ui/icons/{campaign,forge,shop,summon}.png`. Medallion spin and trophy light are runtime-only; reduced motion parks the spin.

## Arena Circuit & Market additions (pass 5)

| File | Use | Provenance / limits |
|---|---|---|
| `arena/arena-source.png` | Arena page backdrop (sand ring, banners, brazier light) | Generated individually from prompt; content↔filename verified via md5/fresh-path reads after a parallel-generation path swap incident; not reviewed in-engine. |
| `shop/shop-front-source.png` | Earlier shop-front scene retained as source art; the Market page now uses the dedicated market hall below | Generated individually from prompt; not reviewed in-engine. |
| `fx/fx-coins.png` | Purchase celebration coins, results purse burst | Procedural ImageMagick: gold discs + rim strokes + keyed holes on one canvas, black fuzz-keyed; corner probe transparent, separate-channel alpha mean 0.19; unverified in-engine. |
| `models/arena-totem.glb` | Circuit totem trophy in a 470x400 SubViewport (plinth, tiers, shaft, gold rings, four-spike crown, finial; 11 meshes) | Authored programmatically with trimesh (original blockout); AABB-normalized at runtime; framing unverified. |

The Market showcases reuse `models/octagonal-pedestal-blockout.glb` and `RELIC_ICONS` quads at runtime (no new files). Reduced motion parks totem/showcase spin and bob; the purchase FX still plays (documented gap).


## Interface kit & reference pass (pass 6)

| File | Use | Provenance / limits |
|---|---|---|
| `ui/kit/plate-9.png` | Nine-slice ink-navy panel behind every large surface (`_draw_box` >= 96x44) | Procedural ImageMagick: gradient + roundrect alpha clip + gold/dark/inner strokes; corner probe alpha 0, center 1. |
| `ui/kit/gilt-9.png` | Gilt-framed plate: results overlay, relic ledger | Same recipe, double gold frame; corner 0 / center 1. |
| `ui/kit/inset-9.png` | Recessed wells (reserved) | Same recipe; corner 0 / center 1. |
| `ui/kit/chip-9.png` | Pill chips (reserved) | Same recipe; corner 0 / center 1. |
| `ui/kit/vignette.png` | Screen veil on every page (under navigation) | Radial ellipse alpha mask (corner ~0.78, center 0, header zone ~0.17), blurred; regenerated with a wide ellipse after the first crop darkened titles. |
| `ui/kit/header-rule.png` | Gold ornament rule under section titles | Gradient lines + diamond; corner alpha 0, diamond 1. |
| `ui/kit/card-face.png` | Woven navy face inside portrait wells (deck grid/detail, summon reveal) | Gradient + noise + inner stroke; corner 0 / center 1. |
| `production/fx/fx-glow-gold.png` | Light pools behind campaign/inventory/shop cards, showcases, stage icons | Solid color + white-to-black radial as alpha; center 1 / corner 0. |
| `production/fx/fx-glow-violet.png` | Active bottom-nav glow (pulsing) | Same recipe, violet. |
| `production/fx/fx-glow-teal.png` | Reserved portal/teal accent | Same recipe, teal. |
| `ui/buttons/{primary,secondary}{,-hover,-pressed}.png` | Regenerated button faces (navy+gold / gold gradient), nine-sliced at runtime | Gradient + roundrect alpha clip + rim/top-light strokes; no diagonal shine (the pass-5 artifact is gone); corners 0 / centers 1. |
| `ui/buttons/{primary,secondary}-ornate.png` | Magenta-keyed navy/brass button faces for full-size desktop actions, with primary/secondary hierarchy | Generated from the reference-only magenta-backed candidates; edge-connected chroma key with 2 px cleanup, premultiplied-alpha resize to 480×120 RGBA; shared across screens in `desktop.gd`, renderer review pending. |
| `ui/kit/ornate-panel-9.png` | Ornate navy/brass nine-slice for inventory ledger/relic tiles, market offers, sparring slots and the unit picker | Generated source retained under `reference-research/ui-redesign-references/`; keyed to 1024×512 RGBA with 2 px edge cleanup; screen composition remains unreviewed in Godot. |
| `production/sparring/training-stand.png` | Isolated wooden pennant-and-chain drill stand used in sparring slot states | Generated against a magenta-family background, keyed and cropped to 288×512 RGBA; the stand is drawn beside live unit/state information; renderer review pending. |
| `production/arena/arena-source.png` | Arena page backdrop — **content corrected this pass** (was cross-wired with the shop) | Same file as pass 5, swapped back into place; identity confirmed by mean-RGB/lower-strip statistics, not by image display. |
| `production/shop/shop-front-source.png` | Retained earlier shop-front source; no longer wired as the desktop Market backdrop | Original candidate preserved for provenance; runtime screen uses `production/shop/market-hall-backdrop.png`. |
| `production/fx/burst-{fire,frost,lightning,poison}.png` | 4-frame elemental projectile/impact strips (512×128) | `tools/gen_pass7_fx.py`; frame0 cell mean alpha ≥ 0.03, corners transparent. |
| `production/fx/{hit-spark,star-burst,shield-hex,arrow-up,arrow-down}.png` | Melee spark, star pop, guard hex, rally/status tags | Same tool; corner α ≈ 0 probes. |
| `production/fx/chest-{closed,open}.png` | Results reward chest (256², open has interior glow) | Same tool; CopyOpacity radial glow (proven recipe). |
| `production/fx/fx-glow-{green,blue,steel,ember}.png` | Rarity glow pools (recolors of the proven gold alpha mask) | Same tool; corner 0 / centre ≥ 0.85. |
| `production/models/summon-core.glb` | Retained emissive core-orb model from the retired 3D Summon gate; not loaded by current Summon runtime | `tools/gen_glb_models.py` (original geometry, GLB 2.0 validated). |
| `production/models/doom-chest.glb` | Prize chest beside the arena totem | Same tool. |
| `ui/coins/coin-64.png`, `ui/coins/coin-spin.png` | Purse icon detail + 8-frame flight spin (512×64 fixed cells) | `tools/gen_pass7_fx.py`; corner α ≈ 0. |
| `ui/medals/medal-{bronze,silver,gold}.png` | Arena circuit medal stamp (64²) | Same tool. |
| `shaders/fx-dissolve-noise.png` | Card-dissolve threshold texture (256² greyscale) | **C++**: `tools/native/fx_noise_gen.cpp` (`make -C tools/native run`); deterministic bytes. |

`assets/backgrounds/main-left.png` / `main-right.png` (portrait-era concepts carrying foreign UI labels) are no longer drawn by the PC interface; the page band now uses `production/world/wilds-panel.png`. The phone hub still references them (out of scope). Nothing from `game-ref` is shipped.


| File | Use | Provenance / limits |
|---|---|---|
| `fx/fx-mist-strip.png` | Two-layer drifting fog on page backdrops and the battle causeway | Procedural ImageMagick: soft mid-band + isotropic blur + light noise; corner alpha 0.002, center 0.46; unverified in-engine. |

### Pass 8 — battle attack & status presentation

| File | Use | Provenance / limits |
|---|---|---|
| `assets/fx/proj-default.png` | Untyped ranged shot (96², pale steel orb) | `tools/gen_pass8_projectiles.py`; corner α = 0 / body α ≥ 0.55 probes. |
| `assets/fx/proj-fire.png` | Fire Ball flight sprite (spiked molten orb) | Same tool; arc + spin applied at runtime. |
| `assets/fx/proj-lightning.png` | Lightning Ball flight sprite (violet crackle orb) | Same tool; fastest flight, extra spark on arrival. |
| `assets/fx/proj-frost.png` | Frost Wave flight sprite (cyan crystal crescent) | Same tool; flat wave, no spin. |
| `assets/fx/proj-poison.png` | Poison Wave flight sprite (green bubble arc) | Same tool; slowest flight. |

Nothing from `game-ref` is shipped; the reference's `Arrows.glb`/`CardFX.glb` names were
study vocabulary only (see `reference-research/BATTLE_ATTACK_AND_STATUS_VFX_STUDY.md`).

### Pass 9 — deck builder interface & directional motion

| File | Use | Provenance / limits |
|---|---|---|
| `assets/production/deck/hero-portrait.png` | Big hero portrait on the deck screen (panel, grid hero card, strip thumb, hero detail) | `generate_image` (1536² navy-and-gold warden bust, no text); `.import` not staged — PNG only. |

### Pass 10 — banners, two trade screens, sparring pit

| File | Use | Provenance / limits |
|---|---|---|
| `assets/production/sparring/sparring-yard-source.png` | Earlier Sparring Pit backdrop retained as source art; superseded by the low-contrast castle-yard backdrop below | `generate_image` (1536×1024 navy-and-gold oil-paint prompt, no text); no longer used by the desktop slot screen. |
| `assets/production/store/store-front-source.png` | The Shop backdrop (supply shelves, brass scale) | `generate_image` (1536×1024 navy-and-gold oil-paint prompt, no text); wired as `STORE_FRONT`. |

Banner sigils, pity bars and faction pips are drawn in code (no bitmap art).

### Pass 10 follow-up — skill icons and elemental-family portrait samples

| File | Use | Provenance / limits |
|---|---|---|
| `assets/production/skills/icon-scorch.png` | SCORCH skill icon (deck detail) | `generate_image` emblem medallion, navy/gold. |
| `assets/production/skills/icon-deep-chill.png` | DEEP CHILL skill icon | Same procedure. |
| `assets/production/skills/icon-venom.png` | VENOM skill icon | Same procedure. |
| `assets/production/skills/icon-surge.png` | SURGE skill icon | Same procedure. |
| `assets/production/skills/icon-regenerate.png` | REGENERATE skill icon | Same procedure. |
| `assets/production/units/wayfarer.png` | Hero portrait sample (horned wayfarer) | Black Deck-style direction: vivid painted fantasy, vertical, non-human majority. **Pending user style approval before the roster batch.** |
| `assets/production/units/warden.png` | Ash Warden sample — stone construct, ember core | Same batch; not yet wired into card draw. |
| `assets/production/units/guard.png` | Iron Guard sample — lightning golem knight | Same batch; not yet wired. |
| `assets/production/units/scout.png` | Ruin Scout sample — crow avian hunter | Same batch; not yet wired. |

The first all-human square-bust portrait batch was generated and then
deleted after art review; the roster re-spec follows
`reference-research/CHARACTER_PORTRAITS_AND_COMBAT_STATS.md` lessons
(creatures/constructs/humanoids, distinct silhouettes, vivid color,
vertical portrait ratio ~0.6–0.85).

### Visual-production prototype — neutral melee cleave

| File | Use | Provenance / limits |
|---|---|---|
| `assets/production/fx/burst-cleave.png` | Neutral-melee impact strip (four 128×128 RGBA cells, 512×128 atlas) | Original Motion Canvas scene at `tools/visual-prototype/src/scenes/cleave.tsx`; exported as four 512×512 frames, then downsampled with Lanczos. Registered in `scripts/fx_director.gd` and used by desktop/hub neutral melee feedback. Godot import/render/readability remain unverified. |

`tools/visual-prototype/promo/` reuses the same high-resolution frames and existing project backdrop/portraits to render a six-second HyperFrames MP4. Its 2048×512 promo strip and MP4 are ignored local outputs, not Godot runtime resources. The MP4 is a workflow proof, not an approved final trailer.

### Phase 2 — deck-builder backdrop

| File | Use | Provenance / limits |
|---|---|---|
| `assets/production/deck/collection-hall-backdrop.png` | Low-contrast archive environment behind the desktop deck/collection UI | Original `generate_image` output, 1376×768, no text/UI/card imagery. Central negative space preserves card/readability hierarchy. Requested through the desktop's asynchronous texture cache on first deck draw; it appears in the current 1920 normal and 1600 reduced composed suites, but that evidence is not an isolated crop/performance acceptance. |

### Reference-targeted inventory, market and sparring backgrounds

| File | Use | Provenance / limits |
|---|---|---|
| `assets/production/vault/artifact-archive-backdrop.png` | Dedicated inventory/archive background with a high skylight and dark lower aisle | Original 1376×768 RGB environment art, no UI or text; source retained under `reference-research/ui-redesign-references/`; drawn once (not tiled) behind dynamic inventory content; renderer review pending. |
| `assets/production/shop/market-hall-backdrop.png` | Market hall background with stained glass, banners and lanterns | Original 1376×768 RGB environment art, no UI or text; source retained under `reference-research/ui-redesign-references/`; drawn once (not tiled) beneath live offer cards; renderer review pending. |
| `assets/production/sparring/sparring-yard-backdrop.png` | Dusk fortress yard background shared by the sparring screen and unit picker | Original 1376×768 RGB environment art with subdued lower/middle areas; source retained under `reference-research/ui-redesign-references/`; drawn once (not tiled); renderer review pending. |

### Selected campaign-route backdrops

| File | Use | Provenance / limits |
|---|---|---|
| `assets/production/campaign/routes/{city,wasteland,forest,desert,mountain,swamp,temple,crypt,island,abyss}-route-backdrop.png` | Biome-specific environment plate in the selected-region campaign view | Ten opaque 1920×1080 RGB derivatives made by `tools/process_campaign_route_backdrops.py` from text-free source drafts in `reference-research/ui-redesign-references/`. A labeled `campaign-route-contact-sheet.png` was visually checked to confirm each biome/source association. The desktop requests the matching plate asynchronously after the overview zoom; node state, route labels, rewards and input remain live. Renderer/composed-screen review is still pending. |

### P3-01 — Archived Summon contact-shadow mask (retired overlay experiment)

| File | Historical use | Provenance / limits |
|---|---|---|
| `assets/production/fx/summon-contact-shadow.png` | Contact shadow Sprite2D from the former standalone-portal 2D experiment; not loaded by the integrated-plate renderer | Original deterministic 512×256 RGBA radial mask from `tools/native/gen_summon_contact_shadow.c` (C11; dependency-free PNG writer; no text or reference pixels). Alpha extrema 0–79/255; center 79/255; corners 0; PNG SHA-256 `5cd17114e45b2221d27e5db6cc01dfa490abf4c56182451eb2ec39be7a406409`. The archived experiment scaled it to 440×40 with 0.42 modulation; the source tool and image regenerate byte-identically on the validated C toolchain. Earlier 3D/standalone-overlay captures are historical and do not validate the current composition. |

The active Summon opening follows the gateway already painted into the selected plate; it adds no contact-shadow mask, separate doorway, or shadow-casting 3D gate. A bounded additive 2D radial sprite enhances that same aperture; it is not a physical light or a second gate. Other page viewports retain their independent light and shadow budgets. Summon presentation remains separate from game/save models, odds, costs, pity, receipts, and input geometry.

The global desktop chrome shares the ornamental button faces across full-size actions, uses adaptive navy/brass panel surfaces on major page cards and windows, and reuses the ornate title/close treatment for modal windows. These are presentation-only changes; game/save models remain authoritative. P2 full-suite evidence and the P3-01 targeted captures are documented in `reference-research/UI_REDESIGN_VISUAL_ACCEPTANCE_PACKET.md`; neither closes P0 or claims target-hardware visual acceptance.
