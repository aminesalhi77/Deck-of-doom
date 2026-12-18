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
