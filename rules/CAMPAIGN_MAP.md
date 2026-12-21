# Campaign map — 100-stage connected road

The desktop campaign is a vertically scrollable road of **100 stable stages** across ten biomes, one for each current card category:

`CITY → WASTELAND → FOREST → DESERT → MOUNTAIN → SWAMP → TEMPLE → CRYPT → ISLAND → ABYSS`

Each biome has ten nodes, in order:

1. **Trailhead** — opens after the previous biome's guardian; the first trailhead is open from the start.
2. **North path** and **south path** — both open after the trailhead. Clearing either opens the long road; the other path can be cleared as optional content.
3. **Levels 04–09** — six connected stages. Each opens after the preceding level, beginning with either cleared path.
4. **Guardian** — opens after Level 09. Its first clear unlocks the next biome.

A fresh run follows one opening path, Levels 04–09, then the guardian. The uncleared opening fork remains optional after the guardian. Existing version-6-and-earlier saves retain their cleared stable IDs and guardian unlocks; any newly inserted middle stages in a biome whose old guardian was already cleared remain available as optional roads rather than closing the next biome.

Stages include ordinary battles, elite encounters, guardians, travel events, treasure caches and rest stops. Elite fights use an explicit enemy Strength bonus. Events offer an aid-or-collect choice; treasure and rest nodes pay a one-time coin reward. Non-battle resolutions are saved transactionally and cannot be farmed by changing an event choice after clearing it.

## Map presentation

The map uses `assets/production/campaign/ashen-road-biome-atlas-clean.png` as a text-free scenic atlas. It has two columns by five rows, in biome reading order. Tinted bands, route connectors, numbered nodes, labels and progress are drawn by GDScript, keeping the map aligned to the live graph. Each biome band is sized for its ten-node route. Selecting a node—including a sealed one—opens its detail panel. Battle details include the leader and all eight enemy cards, Strength/type, first-clear reward range, replay purse, best survivor rating, route requirement and action. Dragging or scrolling traverses the complete road; the frontier control recenters the recommended node.

## Progress, rewards and saves

- `campaign_cleared` persists stable stage IDs. `completed` is the count of unique resolved stages, not an index into the map.
- The old 40 stable IDs remain unchanged. Version-3/4 linear completion counts map to that original ID sequence. Version-5/6 `campaign_cleared` IDs pass through unchanged. Their numeric star keys map through the original 40-stage index list to the matching stable IDs; new saves store stars by stage ID so the 100-stage insertion does not shift ratings.
- Save version 7 adds per-owned-unit card ranks and innate-skill levels. Older saves default to rank 1 and skill level 0. These are separate from rarity stars, campaign survivor ratings and Sparring Pit training levels.
- Battle first-clear coins are `60 + 40 × biomeIndex + 12 × levelIndex + 10 × (stars − 1)`, where biome and level indices are zero-based within the 10×10 road. A first clear pays 60–80 on the opening node; the last guardian pays 528–548. Replays pay 20. These are project tuning choices, not recovered reference rates.
- Treasure, rest and event reward amounts are project constants in `scripts/game_state.gd`. Every first-time node claim rolls back if its save fails.
- Dungeons remain a separate replayable mode and do not participate in campaign unlocks.

## Reference study

The local Black Deck RE decompilation exposes a map flow built around `MapWindow`/`MapStageController` and `MapDotStageUI` (current/locked/active dot states, stars and possible-loot markers). Its `StageInfoWindow` declares a scrollable enemy-card grid, loot scroll, star panel and play action. We adapt the click-a-level → inspect enemy squad/rewards → start flow with this game's original biome atlas, roster data and project reward rules. The reference methods are mostly decompilation stubs, so this is a UI-structure study rather than a claim about hidden runtime behavior; no reference art or balance values are used.

## Implementation and verification

- Data, stable IDs, topology, unlocks, save migration and reward transactions: `scripts/game_state.gd`.
- Original opponent lineups and elite modifiers: `scripts/battle.gd`.
- Desktop map, atlas sampling, input and node actions: `scripts/desktop.gd`.
- The older portrait hub presents a compact card-list fallback using the same route locks and node resolution; the configured main scene is the desktop map.
- `tests/campaign_flow_smoke.gd` covers the 100-node graph, branching, legacy progression shape, optional routes, node types, event finality, rewards and persistence. `tests/desktop_smoke.gd` covers atlas dimensions, graph edges, scrolling, node selection and battle entry. Save migration coverage lives in `tests/summon_transaction_smoke.gd`.
- Godot is unavailable in this environment; run the project smoke scripts and visually inspect the map in a Godot 4.7 runtime before release. `gdtoolkit` parsing and `git diff --check` are static checks only.
