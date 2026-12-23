# Deck of Doom — individual UI pictures

> **Status:** historical asset inventory, not a current screen or routing specification. Use `README.md` and `GAME_RULES.md` for the active desktop scope and implementation notes.

## Scope

The artwork is delivered as separate PNG assets, not assembled main-menu screenshots. Each button, bar, icon and frame is its own file. The GDScript project uses some of these assets in the 1920 × 1080 desktop world, deck, campaign, artifact inventory and battle screens. The earlier portrait hub remains a separate scene. Some additional world-marker destinations remain unavailable; see `README.md` for current gameplay scope.

## Buttons

- `assets/ui/buttons/primary.png` — gold action button.
- `assets/ui/buttons/secondary.png` — steel action button.
- `assets/ui/buttons/circle.png` — empty circular destination button.
- Each button has separate `-hover.png` and `-pressed.png` variants.

## Bars and surfaces

- `assets/ui/bars/top-hud.png` — 720 × 120; empty avatar and currency recesses, with no icons or text baked in.
- `assets/ui/nav-dock.png` — 720 × 140; five empty icon slots and a raised center notch, with no icons or text baked in.
- `assets/ui/panel.png` and `assets/ui/badge.png` — existing reusable surfaces.
- `assets/ui/bars/{health,experience,progress}-{track,fill}.png` — separate bar tracks and colored fills. Position and scale the fill over the track in the UI; the independently illustrated pieces are not pre-aligned.
- `assets/ui/{dialog-panel,tooltip-panel,slot-empty,selected-highlight}.png` — standalone reusable surfaces and transparent-center selection frame.

## Icons

- `assets/ui/icons/campaign.png` — 256 × 256 compass icon.
- `assets/ui/icons/summon.png` — 256 × 256 portal icon.
- `assets/ui/icons/shop.png` — 256 × 256 merchant chest icon.
- `assets/ui/icons/{deck,quests,inventory,dungeon,arena,treasure,guild,forge,market,town}.png` — individually illustrated 256 × 256 icons.
- `assets/ui/icons/alchemist.png` — illustrated alchemist destination icon.
- `assets/ui/icons/{gold,gems,energy}.png` — individual resource icons.
- `assets/ui/icons/element-{fire,frost,poison,lightning}.png` — individual element icons.
- `assets/ui/icons/{attack,health}.png` — individual stat icons.
- `assets/ui/icons/{settings,close,back,add,notification,mail,locked,rank-star,upgrade,rewards}.png` — individual control and progression icons, 256 × 256.
- `assets/ui/icons/{info,search,filter,sort,confirm,melee,ranged,timer,profile,experience}.png` — individual controls, combat types and indicators, 256 × 256.
- `assets/ui/icons/{sound-on,sound-off,pause,play,next,victory,defeat,target,immunity,skill}.png` — individual controls and combat indicators, 256 × 256.

## Character portraits

- `assets/cards/portraits/` contains original portraits for the eight starter units and a shared Hollow enemy. The hero portrait is `assets/production/deck/hero-portrait.png`; the larger current roster is mapped from `assets/production/units/` in `scripts/desktop.gd`.
- `_unit_portrait()` uses the card-face fallback for unit IDs without a mapped portrait; this inventory does not track which current roster entries lack dedicated art.

## Hero and Unit frames

- Hero frames: **360 × 480**. Unit frames: **320 × 440**.
- All five rarities now have separate illustrated Hero and Unit PNGs: Common, Uncommon, Rare, Epic and Legendary.
- The frame centers are transparent for future character art. No character, text, number or star is baked into a frame.
- Files: `assets/cards/frames/{hero|unit}-{rarity}.png`.
- Optional separate assets remain in `assets/cards/backdrops/` and `assets/cards/glows/`.

## Transparency and style

- UI assets have real alpha transparency outside their silhouettes. Dark interiors on buttons and bars are intentional UI surfaces; frame centers and icon cutouts are transparent.
- The two standalone world backgrounds in `assets/backgrounds/` are separate from this individual UI asset pass.
- The visual style is original dark steel, antique gold and restrained cyan; rarity colors distinguish frames.
- This inventory does not identify a generator for this particular UI-picture set; the repository has separate generators for other assets.
