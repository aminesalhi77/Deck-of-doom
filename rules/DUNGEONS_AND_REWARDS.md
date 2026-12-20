# Dungeons and rewards — first playable slice

This is a project design/implementation note, not a claim that every detail matches Black Deck. The reference decompile exposes the shape of dungeon systems, but its method bodies are stubs and do not establish exact costs, timings, loot rates, or balances.

## Black Deck RE study

Read `game-ref/source-code/dump.cs` before designing the screen. Relevant first-party declarations:

- `DungeonHubWindow` sorts `IConfigDungeonChapter` records and builds a set of hub panels.
- `DungeonHubPanel` exposes title/background, energy icon and count, locked/disabled/alert states, and timers. Its tap routes to a pre-battle flow.
- `IConfigDungeonChapter` extends `IConfigCampaignChapter`; its extra data includes an ID, map icon and color, hub ID, card tags, and energy resource type.
- `DungeonsConfig` derives from `CampaignConfig`, has dungeon definitions and chapter stage lists, and exposes whether faction dungeons are locked.
- `IDungeonConfig` contains unlock requirements, gem unlock/period fields, stage loot, and duration cycles.
- `DataRootModelDungeons` keeps progress by dungeon ID. A dungeon progress record contains start/end windows and stage progress; a stage record tracks status, starts, and wins by difficulty.
- The reference has separate all-dungeon and faction-dungeon energy UI. These declarations establish energy-gated and faction-filtered concepts, but not their actual numerical behavior.

No Black Deck art, UI textures, strings, numeric energy costs, or loot values are copied. Values below are our own project decisions.

## Our 1920×1080 implementation

- **Four elemental wings** use the existing battle elements and matching equipment sets: Fire/Sunforged, Frost/Glacial, Poison/Nightfall, and Lightning/Stormcall. The desktop panel uses the existing vault backdrop, element icons, the dark/gold UI kit, and original game copy.
- **Three rooms per wing** reuse the existing six-field/three-reserve battle rules. The existing effect system and C++ presentation remain unchanged; there are no dungeon-only status effects or combat actions.
- **Sequential progression:** room one opens immediately; each first clear opens the next room. Cleared rooms can be replayed. There are no daily rotations or entry-energy costs in this first slice; the codebase has no established dungeon-energy account/timer yet.
- **Coin rewards:** first clears pay 45 / 65 / 85 coins by room. Replays pay 25 coins. The values are project balance constants, not reference-extracted rates.
- **First boss cache per wing:** grants 5 gems and the next unowned relic from that wing's matching artifact set. If that set has no unowned relic left, it substitutes 100 coins. The drop is unique, deterministic, and transactionally saved. Later boss clears do not repeat the gem/relic cache and instead pay the normal replay purse.
- Gems are persisted and displayed, but **there is no gem spending sink yet**. Soul Stones are also not part of this slice; they need their own data/economy design before implementation.
- All rewards, relic ownership, room progress, and run counts are written atomically with rollback if saving fails. Legacy saves can omit the new fields safely.

## Code and verification

- Data, balance, save migration, and atomic claim: `scripts/game_state.gd`.
- Existing combat rules, with dungeon-specific opponent construction: `scripts/battle.gd`.
- Desktop page, room selection, result/return routing: `scripts/desktop.gd`; shared reward state in `scripts/hub.gd`.
- `tests/dungeon_flow_smoke.gd` covers room gating, roster construction, first/replay rewards, unique boss drops, save rollback/reload, and desktop routing.
- Parser gates: `python3 -m gdtoolkit.parser scripts/game_state.gd scripts/battle.gd scripts/hub.gd scripts/desktop.gd tests/dungeon_flow_smoke.gd` (run individually; gdtoolkit accepts one file per call). No Godot engine was installed for this pass, so the smoke script is prepared but cannot be executed here.
