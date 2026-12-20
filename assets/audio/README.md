# Original audio assets

These WAVs were synthesized for Deck of Doom with the standard-library script
`tools/audio/generate_original_audio.py`; they are not copied from the Black
Deck reference files in `game-ref/audio/`.

- `music/wilds_ambient.wav` — soft, slow exploration loop.
- `music/battle_pulse.wav` — restrained pulse for combat screens.
- `sfx/` — original UI, card, elemental attack, summon, reward, victory, and
  defeat cues.

Regenerate the assets from the repository root with:

```sh
python3 tools/audio/generate_original_audio.py
```

The audio preferences are stored separately from the game save, so changing
volume or mute does not alter progression data.
