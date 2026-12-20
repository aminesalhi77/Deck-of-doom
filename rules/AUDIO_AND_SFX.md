# Audio and sound effects

All current sound files are original procedural syntheses for Deck of Doom. They are generated locally and are not copied from `game-ref/audio/` or any third-party soundtrack.

## Current implementation

- `assets/audio/music/wilds_ambient.wav` is a 48-second looping exploration bed.
- `assets/audio/music/battle_pulse.wav` is a 45.7-second looping combat bed.
- `assets/audio/sfx/` contains short UI, card-selection, melee/ranged, elemental, summon, reward, battle-start, victory, and defeat cues.
- `scripts/audio_manager.gd` is registered as the `AudioManager` autoload. It maintains one music player and a small pooled SFX player set; dungeon, campaign, arena, and other non-battle screens use the ambient loop, while battle uses the pulse loop.
- The desktop footer opens a sound panel with independent music and SFX levels, a mute toggle, and a preview button. Audio preferences are written to `user://deck_of_doom_audio.cfg`, separately from progression saves.
- Battle hit sounds are selected from the combat event's element and attack type. Card selection, summon reveal, battle result, coin reward, and relic reward each have their own cues.

## Rebuilding and checking

Run `python3 tools/audio/generate_original_audio.py` from the repository root to recreate the WAV assets using Python's standard library. The generator is deterministic. The tracks are 22,050 Hz, 16-bit stereo; the short effects are 22,050 Hz, 16-bit mono.

GDScript parser and linter checks cover the audio manager. A Godot runtime playback/listening pass is still needed to tune loudness, transitions, and the mix on actual speakers; Godot was not available for this implementation pass.
