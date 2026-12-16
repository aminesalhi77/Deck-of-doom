# Deck of Doom — interface direction

## Current direction

A restrained dark tactical card game: charcoal/navy surfaces, oxidized brass, pale ivory type and small cyan/ember accents. The supplied Black Deck screenshots informed the *functions* (hub destinations, persistent navigation, collections, shop categories), not the art or UI. We do not copy its logo, characters, layout, labels, or assets.

The menu direction is implemented in C++ and documented in `docs/UI_PLAN.md`. The older `art/reference/deck-of-doom-interface.png` is a legacy battle composition reference, not the current menu reference.

## Menu requirements implemented

- **Home:** an illustrated environment with circular Campaign, Deck, Shop and Quick Battle buttons. Desktop uses a wide composition and top navigation; portrait retains a small Settings circle and bottom navigation.
- **Campaign:** one long continuous map with four biomes, horizontal stage rows, vertical progression, and two-axis scrolling.
- **Deck:** separate Heroes and Units sections, scrollable collections, and a current six-unit loadout. Hero/unit artwork is deliberately deferred; faction symbols are placeholders.
- **Rarity:** five distinct transparent frames and frame-edge effects: Common, Uncommon, Rare, Epic and Legendary.
- **Shop:** Featured, Currencies and Gifts sections in a scrollable page; local prototype purchases only.

## Assets used in-game

- `game/assets/backgrounds/hub-world-desktop.webp` — original wide PC hub; `hub-world.webp` — original portrait hub.
- `game/assets/backgrounds/campaign-route.webp` — continuous four-biome campaign map.
- `game/assets/ui/button-ashen.png` — restrained 9-slice button.
- `game/assets/ui/panel-ashen.png` — restrained 9-slice panel.
- `game/assets/ui/circle-button.png` — circular destination/stage button.
- `game/assets/ui/frame-{common,uncommon,rare,epic,legendary}.png` — rarity frames.
- `game/assets/ui/card-backdrop.png` — dark backdrop behind faction placeholders.
- `game/assets/ui/glow.png`, `vignette.png`, `emblem-ashen.png` — lighting and identity.
- Existing `arena.webp`, `campaign.webp`, `button.png`, `card-frame.png` and `crest.png` remain as legacy assets; the new menu UI uses the ashen kit above.

## Effects

- C++ ambient mist, sparse embers, water glints and lantern flicker on the hub; campaign particles stay behind the route and nodes.
- Rarity sparks follow frame edges, never names or stats; intensity rises with rarity.
- Battle attack trails and impact rings use a soft radial glow, not full-screen bloom or flashes.
- VFX off and reduced motion disable ambient/rarity/attack effects; static rarity and selection remain visible.

## Regeneration

`PYTHONPATH=/tmp/deck-tools python3 scripts/process_assets.py` regenerates the procedural kit and import metadata. Raw generated sources are ignored under `art/source/`; processed assets are committed under `game/assets/`.
