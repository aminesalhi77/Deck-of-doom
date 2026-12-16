# Deck of Doom — menu and interaction plan

## What the supplied screenshots informed

The screenshots were used as functional references only. They show a persistent resource bar, an illustrated hub with destination hotspots, fixed bottom navigation, deck/collection management, shop categories and scrolling, and clear progress/notification states. We are not copying Black Deck's artwork, logo, colors, labels, layout, or UI assets.

## User corrections applied

1. **Campaign:** one continuous, tall map; four distinct biomes; stages in horizontal rows; progression moves upward through biomes. The viewport scrolls vertically and sideways, and the camera follows the selected stage.
2. **Deck:** separate Heroes and Units sections. Both collections scroll; units also remain in the current six-slot loadout. Hero artwork and unit artwork are deliberately deferred: the cards show faction symbols and dark procedural backdrops instead.
3. **Rarity:** Common, Uncommon, Rare, Epic and Legendary each have a distinct transparent frame, color, and edge effect. The frame treatment is visible without animation; effects never cover card names or stats.
4. **Shop:** Featured, Currencies and Gifts are separate sections in one scrollable page. Category buttons jump to their sections; purchases remain local prototype interactions.
5. **Hub:** circular destination buttons sit over an illustrated environment. The background has slow mist, water glints, lantern flicker and sparse embers. No character art is generated.

## Layout and interaction

- Desktop design space: `1280 × 720`; portrait design space: `720 × 1280`. The root uses `canvas_items` / `expand`; a native C++ layout layer selects desktop or portrait from the viewport aspect and keeps the UI at a uniform scale while expanding available space. Android defaults to portrait.
- Desktop: fixed top navigation, top-right resources, and wide layouts. Portrait: fixed bottom navigation and top-left resources. Battle hides navigation in both layouts.
- Home: desktop title and atmosphere on the left, circular Campaign, Deck, Shop and Quick Battle destinations across the illustrated environment; portrait retains the vertical composition and a small Settings circle.
- Campaign: `1080 × 2880` content, `672 × 760` portrait viewport; desktop uses a wider map viewport with region navigation and stage details in side columns. Twelve circular stages are arranged in four horizontal rows of three, alternating direction; four biomes run from Ashen Coast at the bottom to Void Citadel at the top. The camera follows the selected stage and clamps to the actual viewport size. Locked stages are inspectable but not enterable.
- Deck: portrait has the six-unit loadout at the top and Heroes/Units below; desktop places the loadout in a left panel and separate Heroes/Units collections in a right-hand scrollable column. Each collection row scrolls horizontally. Hero slots are previews/placeholders, not generated characters.
- Shop: Featured, Currencies and Gifts sections; vertical scrolling; quick-jump category buttons; no real payments. Desktop uses a wide featured banner and two columns for Currencies/Gifts.
- Settings: audio, VFX/particles, screen shake, reduced motion and fullscreen.

## Visual language

- Base: ink navy / charcoal `#0B1118`, panel `#141E27`.
- Text: warm ivory `#E8DFCB`; muted `#8A9AA5`.
- Primary: oxidized brass `#B68A4E`; secondary: muted cyan `#58BBC3`; danger/ember `#D66B3C`.
- Rarity: Common steel `#8C9EAD`, Uncommon muted green `#63AD78`, Rare cyan `#4FB3E0`, Epic violet `#AB73D1`, Legendary brass `#E0A64A`.
- UI surfaces are dark metal with clipped corners and restrained single-line borders. No ornate filigree, skulls, wings, horns, or generic fantasy clutter.

## Effects and accessibility

- Hub/campaign: slow mist bands, sparse embers, cyan water glints and low-intensity lantern flicker. The map itself remains readable.
- Circular destinations: distinct normal, hover, pressed and disabled states; labels remain outside the circle.
- Rarity: Common has no particle effect; Uncommon 1 edge spark; Rare 2; Epic 3; Legendary 5. Sparks follow the frame perimeter, not the card center or stats.
- Battle: short attack trail, soft radial glow, impact ring and eight restrained rays. No full-screen flash.
- Shadows: baked into panel/button assets and text shadows; vignette darkens edges without obscuring the center.
- VFX off disables ambient and rarity effects and stops active FX. Reduced motion also disables them and resets screen shake; selection and rarity remain visible through static frame/color changes.

## Assets

- `game/assets/backgrounds/hub-world-desktop.webp` — original wide PC hub; `hub-world.webp` — original portrait hub. Neither contains UI or characters.
- `game/assets/backgrounds/campaign-route.webp` — one continuous four-biome map, no UI or characters.
- `game/assets/ui/button-ashen.png` — 9-slice primary/secondary button texture.
- `game/assets/ui/panel-ashen.png` — 9-slice dark-metal panel texture.
- `game/assets/ui/circle-button.png` — circular destination/stage button texture.
- `game/assets/ui/frame-{common,uncommon,rare,epic,legendary}.png` — distinct transparent rarity frames.
- `game/assets/ui/card-backdrop.png` — dark faction-symbol backdrop; no character art.
- `game/assets/ui/glow.png`, `vignette.png`, `emblem-ashen.png` — procedural lighting and identity assets.

## Scope boundary

The current combat prototype still uses six unit slots and a separate hero-health value. The deck UI previews hero slots separately, but hero/unit artwork, a full nine-card combat formation, a complete campaign, advanced AI, multiplayer and real monetization are not implemented here.
