# Pass 11 — prioritized reference-to-project study

Full evidence, current-branch assessment, comparison table, cautions and prioritized follow-through: [`reference-research/PASS11_REFERENCE_TO_IMPLEMENTATION_STUDY.md`](reference-research/PASS11_REFERENCE_TO_IMPLEMENTATION_STUDY.md).

## Summary

- Black Deck's map window declares separate campaign/dungeon scroll controllers; chapter/stage data includes map positions, banner IDs, enemy-card records and star-threshold fields; exported map-node hierarchies include active/locked/current/star/loot states. Partial ISIL supports controller delegation and scroll centering only. Exact runtime layout, unlocks, thresholds, star formula, rewards and transitions remain unverified; reference assets are not to be reused.
- Deck of Doom already has 100 stable-ID campaign stages in ten biomes, 109 graph edges, optional branches, per-biome guardians, non-battle resolution, save-safe clear/reward handling, and the in-progress original illustrated map redesign. Existing campaign work is a baseline, not a request to rebuild it; Campaign remains reached from the world landmark or War Table, not a persistent tab.
- The existing redesign criteria remain: no persistent Campaign item; clickable illustrated biome regions; hover outline/glow; zoom into level routes; preserve progression data. Keep these, and compare the current implementation against them rather than rebuilding the map.
- Top priority: verify the current overview and route screens in a real Godot 4.7 renderer at design and smaller PC sizes. Current smoke tests are not graphical acceptance. **No rendered review was possible in this study because Godot is unavailable on PATH.**
- The older `rules/CAMPAIGN_MAP.md` and campaign passage in `GAME_RULES.md` still describe the previous scroll-road/atlas presentation. Reconcile those docs only after rendered acceptance; keep their valid progression/reward/migration rules.
- Then unify stage prerequisites, visible edges and frontier UI around validated stable-ID graph data without changing progression; preserve the shared route layout unless rendered review shows it does not fit.
- After that, playtest campaign difficulty/variety with multiple legal decks and audit stage pacing. Add authored enemy profiles only for evidenced shortcomings.
- No new art or code changes are recommended before the graphical review; do not copy reference art or infer mechanics from stub declarations.

## Deliverables

- Research: `reference-research/PASS11_REFERENCE_TO_IMPLEMENTATION_STUDY.md`
- Implementation sequence and acceptance checks: `PASS11_PLAN.md`

No gameplay code, campaign art, or existing branch changes were modified by Pass 11. No Godot tests were run. `git diff --check` passed before these documents were written.
