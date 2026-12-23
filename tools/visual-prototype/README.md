# Deck of Doom visual-production prototype

This is a small, isolated workflow that builds one original neutral-melee hit effect for **both** Godot and a short promo render.

## Output split

- `assets/production/fx/burst-cleave.png` — the Godot-facing sprite strip, four 128×128 RGBA cells (512×128 total). `scripts/fx_director.gd` maps it as a four-frame burst. Desktop and hub use it for a neutral melee impact; reduced-motion handling is unchanged. This is the runtime candidate and still needs visual review in Godot.
- `promo/assets/fx/cleave-sequence.png` — the same Motion Canvas frames at 512×512 per cell (2048×512 total), prepared locally for the promo. It is ignored by Git and is **not** a runtime dependency.
- `renders/deck-of-doom-cleave-promo.mp4` — a six-second, 1920×1080, 30 fps HyperFrames render. It uses the existing battle backdrop, Warden and Road Hollow portraits, the shared cleave effect, and the project road sigil. It is rendered media, not a Godot scene, asset, or gameplay cinematic. Render outputs are ignored by Git.

The effect is original project art: a fast steel/teal wake, gilt blade edge, cross-cut and departing fragments. `black_deck_re` is not used as an art source.

## Build and render

Requirements: Node.js 22.19 or newer, npm, Python 3.10 or newer, and Pillow 13.0.0. The npm lockfile and Python requirement pin the toolchain; all packages are development-only.

```sh
cd tools/visual-prototype
npm ci
python3 -m pip install -r requirements.txt
npm run asset:build
npm run promo:check
npm run promo:render
```

`asset:build` starts the Motion Canvas editor locally in the bundled headless Chromium, renders four transparent PNG frames, packs the Godot and promo strips, and stages local source images/fonts for HyperFrames. The promo wrapper points HyperFrames at the local Chromium, FFmpeg and FFprobe packages and sets `HYPERFRAMES_NO_TELEMETRY=1` and `DO_NOT_TRACK=1`. The composition has no remote script, font, media or network dependency.

Useful outputs:

- Godot atlas: `../../assets/production/fx/burst-cleave.png`
- Promo MP4: `renders/deck-of-doom-cleave-promo.mp4`
- Promo source: `promo/index.html` and `promo/SPEC.md`
- Motion Canvas scene: `src/scenes/cleave.tsx`

The build uses the Linux x64 FFmpeg/FFprobe packages for this sandbox. On another OS, point `HYPERFRAMES_FFMPEG_PATH` and `HYPERFRAMES_FFPROBE_PATH` at local compatible executables (and update the wrapper/package set as needed).

## Element battle FX: Three.js to Godot

`preview/battle_element_fx.html` builds a deterministic 12-row, 8-frame transparent atlas with the local Three.js module. It contains fire, frost, poison and lightning rows for ranged projectiles, ranged impacts and warrior (melee) slashes. Regenerate it from this directory with:

```sh
npm run battle-fx:build
```

The output is `../../assets/production/fx/battle-element-vfx.png` (1024×1536; 128×128 cells). `scripts/fx_director.gd` plays its atlas rows with native Godot `Sprite2D` animations; the game does not load or run Three.js. `scripts/desktop.gd` triggers the projectile, impact and melee rows from committed battle events. Reduced motion skips the animated atlas. The generator and preview are the editable source; the PNG is the runtime asset.

## Tool fit and limits

- **Three.js** creates the elemental frame atlas; Godot imports and plays it as a native sprite sheet.
- **Motion Canvas** authors and exports the reusable neutral-melee frame sequence; the low-resolution atlas is the Godot integration path.
- **HyperFrames** composes the same effect with existing game imagery and exports an MP4. The MP4 is for review/promotion only.
- **FFmpeg** encodes the HyperFrames render; it does not create the sprite design.
- **Whisper** is not used: this prototype has no voiceover or dialogue to transcribe. It would help time captions from approved spoken audio, not generate visual assets.
- Blender is not involved in this 2D effect. The vendored Blender skills remain unrun because Blender is unavailable.

The promo is intentionally silent, contains no new voice/music, and is a workflow proof rather than an approved final trailer. The prototype's high-resolution sequence and MP4 remain ignored local outputs. Godot is unavailable in the current environment, so the atlas import, in-game scale, and runtime behavior remain unverified.
