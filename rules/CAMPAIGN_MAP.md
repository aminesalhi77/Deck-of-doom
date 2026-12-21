# Campaign map — first connected slice

This is an original project design. It borrows the broad idea of a branching campaign journey, not Black Deck RE's art, names, map layouts, copy, or unrecovered balance values.

## Map structure

The PC campaign is one vertically scrollable road containing 40 stable nodes across ten biomes, one for each current card category:

`CITY → WASTELAND → FOREST → DESERT → MOUNTAIN → SWAMP → TEMPLE → CRYPT → ISLAND → ABYSS`

Each biome has four nodes:

1. **Trailhead encounter** — opens after the previous biome's guardian (the first trailhead is always open).
2. **North route** — opens after the trailhead.
3. **South route** — also opens after the trailhead; this remains an optional side route after the player clears the other fork.
4. **Guardian** — opens after either route node is resolved. Its victory opens the next biome.

The map draws both forks and the merge into the guardian, then a link to the next biome. `campaign_next_stage()` points at the main-road frontier, but selecting the sibling route remains a player choice. Encounters, elite fights, travel events, treasure caches and rest stops are distributed through the route nodes; each biome closes with a battle guardian. Elite fights use an explicit enemy Strength bonus. Events offer an aid-or-collect choice; treasure and rest nodes pay a one-time coin reward. Non-battle node resolutions are saved transactionally and cannot be farmed by changing the event choice after clearing it.

The desktop map is not a single generated bitmap: it is drawn in GDScript as ten biome bands, original silhouette motifs, exact connector paths, and numbered circular nodes. This keeps the forks and scroll positions aligned with the actual campaign graph. Clicking a node (even a sealed one) selects it in the right-hand detail panel; battle nodes show the leader plus all eight enemy cards, Strength/type, first-clear coin range, replay purse, star record, route requirement and action. Non-battle nodes show their one-time reward or event choice. Dragging or scrolling moves through the entire road; the frontier control recenters the next recommended node.

### Reference study

The local Black Deck RE decompilation exposes a map flow built around `MapWindow`/`MapStageController` and `MapDotStageUI` (current/locked/active dot states, stars and possible-loot markers). Its `StageInfoWindow` declares a scrollable enemy-card grid, loot scroll, star panel, and play action. We adapt that click-a-level → inspect enemy squad/rewards → start flow with this game's original procedural art, roster data, and project reward rules. The reference methods are mostly decompilation stubs, so this is a UI-structure study rather than a claim about its hidden runtime behavior; no reference art or balance values are used.

## Progress, rewards and saves

- `campaign_cleared` persists stable node IDs, rather than relying on a branch-shaped map being representable by a linear prefix. `completed` remains a compatibility/count field and now means uniquely resolved nodes.
- Existing version-3 and version-4 saves that contain only `completed` are migrated by mapping their cleared prefix to the first stable node IDs. Existing stage-indexed star records remain aligned with the original first six encounter indices.
- Battle first clears retain the project's provisional `60 + 30 × zero-based node index` coin curve and up to 20 extra coins for the three-star survivor rating. Battle replays pay the existing flat 20. These are project values, not verified reference rates.
- Treasure, rest and event reward amounts are project tuning constants in `scripts/game_state.gd`. Every first-time node claim rolls back if its save fails.
- The existing battle engine, deck rules and reward transaction are reused. Dungeons remain a separate replayable mode and do not participate in campaign unlocks.

## Implementation and verification

- Data, route unlocks, save migration and node reward transactions: `scripts/game_state.gd`.
- Original opponent lineups and elite modifiers: `scripts/battle.gd`.
- Main PC map, input and node actions: `scripts/desktop.gd`.
- The older portrait hub presents a compact card-list fallback but uses the same route locks and node resolution; the configured main scene is the desktop map.
- `tests/campaign_flow_smoke.gd` covers branching, optional routes, node types, event choice finality, rewards and persistence. `tests/desktop_smoke.gd` covers map selection, drag scrolling, locked-node inspection and battle entry. Save migration coverage lives in `tests/summon_transaction_smoke.gd`.
- Godot is unavailable in this environment; use the project smoke scripts in a Godot 4.7 runtime before release. `gdtoolkit` parsing and `git diff --check` are static checks only.
